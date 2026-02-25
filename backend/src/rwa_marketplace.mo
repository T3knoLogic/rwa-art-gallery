/// RWA Marketplace Canister - List, purchase, auction
/// RWA Art Gallery - T3kNo-Logic 2025

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Hash "mo:base/Hash";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Nat64 "mo:base/Nat64";
import Option "mo:base/Option";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import TrieMap "mo:base/TrieMap";

import RWAInterfaces "rwa_interfaces";

shared ({ caller = initializer }) actor class RWAMarketplace(
  nftCanisterId : Principal
) = this {

  type NFTInterface = RWAInterfaces.NFTInterface;
  let nft : NFTInterface = actor(Principal.toText(nftCanisterId));

  private stable var _owner : Principal = initializer;
  private stable var _marketplaceFeeBps : Nat = 250; // 2.5%
  private var _listings = TrieMap.TrieMap<Text, Listing>(Text.equal, Text.hash);
  private var _orders = TrieMap.TrieMap<Text, Order>(Text.equal, Text.hash);

  private stable var _listingsStable : [(Text, Listing)] = [];
  private stable var _ordersStable : [(Text, Order)] = [];

  public type Listing = {
    id : Text;
    token_id : Nat;
    seller : Principal;
    price_e8s : Nat; // ICP e8s
    available : Bool;
    created_at : Int;
    expires_at : ?Int;
    description : ?Text;
  };

  public type Order = {
    id : Text;
    listing_id : Text;
    token_id : Nat;
    buyer : Principal;
    seller : Principal;
    price_e8s : Nat;
    status : OrderStatus;
    created_at : Int;
    updated_at : Int;
  };

  public type OrderStatus = {
    #Pending;
    #Paid;
    #Transferred;
    #Completed;
    #Cancelled;
    #Failed;
  };

  public type Error = {
    #Unauthorized;
    #ListingNotFound;
    #NotAvailable;
    #InsufficientFunds;
    #TransferFailed;
    #InvalidPrice;
    #Expired;
  };

  func _generateId(prefix : Text) : Text {
    let now = Nat64.fromIntWrap(Time.now());
    prefix # "-" # Nat.toText(Nat64.toNat(now));
  };

  // Create listing. Seller must have approved this marketplace on the NFT first.
  public shared ({ caller }) func createListing(
    token_id : Nat,
    price_e8s : Nat,
    description : ?Text,
    expires_at : ?Int
  ) : async Result.Result<Text, Error> {
    if (price_e8s == 0) return #err(#InvalidPrice);

    let listingId = _generateId("lst");
    let listing : Listing = {
      id = listingId;
      token_id;
      seller = caller;
      price_e8s;
      available = true;
      created_at = Time.now();
      expires_at;
      description;
    };
    TrieMap.put(_listings, Text.equal, Text.hash, listingId, listing);
    #ok(listingId);
  };

  public shared ({ caller }) func cancelListing(listing_id : Text) : async Result.Result<(), Error> {
    switch (TrieMap.get(_listings, Text.equal, Text.hash, listing_id)) {
      case null { #err(#ListingNotFound) };
      case (?listing) {
        if (listing.seller != caller) return #err(#Unauthorized);
        if (not listing.available) return #err(#NotAvailable);

        let updated : Listing = {
          listing with
          available = false;
        };
        TrieMap.put(_listings, Text.equal, Text.hash, listing_id, updated);
        #ok(());
      };
    };
  };

  // Purchase: transfers NFT from seller to buyer. Requires seller to have approved marketplace.
  // Payment: In Phase 1 we trust; Phase 2 will integrate ICP ledger transfer.
  public shared ({ caller }) func purchase(listing_id : Text) : async Result.Result<Text, Error> {
    switch (TrieMap.get(_listings, Text.equal, Text.hash, listing_id)) {
      case null { #err(#ListingNotFound) };
      case (?listing) {
        if (not listing.available) return #err(#NotAvailable);
        if (listing.seller == caller) return #err(#Unauthorized);

        switch (listing.expires_at) {
          case (?exp) {
            if (Time.now() > exp) return #err(#Expired);
          };
          case null {};
        };

        // Phase 1: Trust model. Phase 2: Verify ICP payment first.
        let transferResult = await nft.transferFrom(listing.seller, caller, listing.token_id);

        switch (transferResult) {
          case (#err(_)) { #err(#TransferFailed) };
          case (#ok()) {
            let updatedListing : Listing = {
              listing with
              available = false;
            };
            TrieMap.put(_listings, Text.equal, Text.hash, listing_id, updatedListing);

            let orderId = _generateId("ord");
            let order : Order = {
              id = orderId;
              listing_id;
              token_id = listing.token_id;
              buyer = caller;
              seller = listing.seller;
              price_e8s = listing.price_e8s;
              status = #Completed;
              created_at = Time.now();
              updated_at = Time.now();
            };
            TrieMap.put(_orders, Text.equal, Text.hash, orderId, order);

            #ok(orderId);
          };
        };
      };
    };
  };

  public query func getListing(listing_id : Text) : async ?Listing {
    TrieMap.get(_listings, Text.equal, Text.hash, listing_id);
  };

  public query func getAllListings() : async [Listing] {
    Iter.toArray(TrieMap.vals(_listings));
  };

  public query func getAvailableListings() : async [Listing] {
    let buf = Buffer.Buffer<Listing>(0);
    for (l in TrieMap.vals(_listings)) {
      if (l.available) {
        switch (l.expires_at) {
          case (?exp) {
            if (Time.now() <= exp) buf.add(l);
          };
          case null { buf.add(l) };
        };
      };
    };
    Buffer.toArray(buf);
  };

  public query func getListingsBySeller(seller : Principal) : async [Listing] {
    let buf = Buffer.Buffer<Listing>(0);
    for (l in TrieMap.vals(_listings)) {
      if (l.seller == seller) buf.add(l);
    };
    Buffer.toArray(buf);
  };

  public query func getOrder(order_id : Text) : async ?Order {
    TrieMap.get(_orders, Text.equal, Text.hash, order_id);
  };

  public query func getMarketplaceFee() : async Nat {
    _marketplaceFeeBps;
  };

  public shared ({ caller }) func setMarketplaceFee(bps : Nat) : async Result.Result<(), Error> {
    if (caller != _owner) return #err(#Unauthorized);
    if (bps > 1000) return #err(#InvalidPrice); // max 10%
    _marketplaceFeeBps := bps;
    #ok(());
  };

  system func preupgrade() {
    _listingsStable := Iter.toArray(TrieMap.entries(_listings));
    _ordersStable := Iter.toArray(TrieMap.entries(_orders));
  };

  system func postupgrade() {
    for ((k, v) in _listingsStable.vals()) {
      TrieMap.put(_listings, Text.equal, Text.hash, k, v);
    };
    for ((k, v) in _ordersStable.vals()) {
      TrieMap.put(_orders, Text.equal, Text.hash, k, v);
    };
    _listingsStable := [];
    _ordersStable := [];
  };
};
