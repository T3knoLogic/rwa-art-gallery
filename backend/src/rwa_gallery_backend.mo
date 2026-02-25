/// RWA Gallery Backend - Main API orchestrator
/// RWA Art Gallery - T3kNo-Logic 2025

import Principal "mo:base/Principal";
import Result "mo:base/Result";

import RWAInterfaces "rwa_interfaces";

shared ({ caller = initializer }) actor class RWAGalleryBackend(
  nftCanisterId : Principal,
  marketplaceCanisterId : Principal
) = this {

  type RWAMetadata = RWAInterfaces.RWAMetadata;
  type Collection = RWAInterfaces.Collection;
  type MintArgs = RWAInterfaces.MintArgs;

  let nft : RWAInterfaces.NFTBackendInterface = actor(Principal.toText(nftCanisterId));
  let marketplace : RWAInterfaces.MarketplaceInterface = actor(Principal.toText(marketplaceCanisterId));

  private stable var _owner : Principal = initializer;

  // Re-export types for frontend convenience
  public type NFTError = RWAInterfaces.NFTError;
  public type MarketplaceError = RWAInterfaces.MarketplaceError;
  public type Listing = RWAInterfaces.Listing;
  public type MintArgs = RWAInterfaces.MintArgs;
  public type Collection = RWAInterfaces.Collection;

  // --- Collections ---
  public shared ({ caller }) func createCollection(
    id : Text,
    name : Text,
    description : Text,
    artist : Text,
    total_supply : Nat,
    royalty_percentage : ?Nat
  ) : async Result.Result<Text, NFTError> {
    await nft.createCollection(id, name, description, artist, total_supply, royalty_percentage);
  };

  public query func getCollection(id : Text) : async ?Collection {
    await nft.getCollection(id);
  };

  public query func listCollections() : async [Collection] {
    await nft.listCollections();
  };

  // --- Mint ---
  public shared ({ caller }) func mint(args : MintArgs) : async Result.Result<Nat, NFTError> {
    await nft.mint(args);
  };

  public query func metadata(token_id : Nat) : async ?RWAMetadata {
    await nft.metadata(token_id);
  };

  public query func tokensByOwner(owner : Principal) : async [Nat] {
    await nft.tokensByOwner(owner);
  };

  public query func tokensByCollection(collection_id : Text) : async [Nat] {
    await nft.tokensByCollection(collection_id);
  };

  public query func totalSupply() : async Nat {
    await nft.totalSupply();
  };

  // --- Marketplace ---
  public shared ({ caller }) func createListing(
    token_id : Nat,
    price_e8s : Nat,
    description : ?Text,
    expires_at : ?Int
  ) : async Result.Result<Text, MarketplaceError> {
    await marketplace.createListing(token_id, price_e8s, description, expires_at);
  };

  public shared ({ caller }) func purchase(listing_id : Text) : async Result.Result<Text, MarketplaceError> {
    await marketplace.purchase(listing_id);
  };

  public query func getListing(listing_id : Text) : async ?Listing {
    await marketplace.getListing(listing_id);
  };

  public query func getAvailableListings() : async [Listing] {
    await marketplace.getAvailableListings();
  };

  public query func getAllListings() : async [Listing] {
    await marketplace.getAllListings();
  };

  // --- Canister IDs for frontend ---
  public query func getCanisterIds() : async { nft : Principal; marketplace : Principal } {
    { nft = nftCanisterId; marketplace = marketplaceCanisterId };
  };

  public query func getNftCanisterId() : Principal { nftCanisterId };
  public query func getMarketplaceCanisterId() : Principal { marketplaceCanisterId };
};
