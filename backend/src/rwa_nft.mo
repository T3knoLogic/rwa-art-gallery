/// RWA NFT Canister - ICRC-37 Style for Physical Art
/// RWA Art Gallery - T3kNo-Logic 2025
/// Real World Asset certified NFTs for physical artwork

import Array "mo:base/Array";
import Blob "mo:base/Blob";
import Buffer "mo:base/Buffer";
import Hash "mo:base/Hash";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import TrieMap "mo:base/TrieMap";

// RWA Physical Art Metadata - aligns with ICRC-7/37 and physical asset certification
module RWATypes {
  public type Medium = {
    #Oil;
    #Acrylic;
    #Watercolor;
    #Ink;
    #Charcoal;
    #Pastel;
    #Sculpture;
    #Photography;
    #Mixed;
    #Digital;
    #Other : Text;
  };

  public type ArtAttribute = {
    trait_type : Text;
    value : Text;
    display_type : ?Text;
  };

  // Certificate of Authenticity / physical provenance
  public type ProvenanceRecord = {
    event : Text; // "creation" | "sale" | "transfer" | "exhibition"
    timestamp : Int;
    actor : Text; // principal or agent
    details : ?Text;
  };

  // Digital asset reference (photo of physical art)
  public type AssetRef = {
    library_id : Text;
    title : Text;
    location : Text; // URL or canister reference
    content_type : Text; // "image/jpeg" | "image/png" etc
    content_hash : Text;
    size : Nat;
    sort : Nat;
  };

  public type RWAMetadata = {
    id : Text;
    name : Text;
    description : Text;
    artist : Text;
    artist_principal : Principal;
    collection : Text;
    medium : Medium;
    // Physical dimensions (cm)
    width_cm : ?Float;
    height_cm : ?Float;
    depth_cm : ?Float;
    // RWA certification
    certificate_of_authenticity : ?Text;
    physical_location : ?Text;
    year_created : ?Nat;
    attributes : [ArtAttribute];
    assets : [AssetRef]; // Photos of the physical piece
    provenance : [ProvenanceRecord];
    royalty_percentage : Nat; // basis points e.g. 250 = 2.5%
    minted_at : Int;
    owner : Principal;
  };

  public type Collection = {
    id : Text;
    name : Text;
    description : Text;
    artist : Text;
    total_supply : Nat;
    minted : Nat;
    royalty_percentage : Nat;
  };
};

shared ({ caller = initializer }) actor class RWANFT() = this {
  type RWAMetadata = RWATypes.RWAMetadata;
  type Collection = RWATypes.Collection;
  type ArtAttribute = RWATypes.ArtAttribute;
  type AssetRef = RWATypes.AssetRef;
  type Medium = RWATypes.Medium;
  type ProvenanceRecord = RWATypes.ProvenanceRecord;

  // State
  private stable var _nextTokenId : Nat = 0;
  private stable var _totalSupply : Nat = 0;
  private stable var _owner : Principal = initializer;
  private var _operators = TrieMap.TrieMap<Principal, Bool>(Principal.equal, Principal.hash);
  private var _tokens = TrieMap.TrieMap<Nat, RWAMetadata>(Nat.equal, Hash.hash);
  private var _balances = TrieMap.TrieMap<Principal, Nat>(Principal.equal, Principal.hash);
  // ICRC-37: approvals (operator approved for token)
  private var _approvals = TrieMap.TrieMap<Nat, Principal>(Nat.equal, Hash.hash);
  private var _collections = TrieMap.TrieMap<Text, Collection>(Text.equal, Text.hash);

  // Stable storage for upgrades
  private stable var _tokensStable : [(Nat, RWAMetadata)] = [];
  private stable var _balancesStable : [(Principal, Nat)] = [];
  private stable var _approvalsStable : [(Nat, Principal)] = [];
  private stable var _collectionsStable : [(Text, Collection)] = [];
  private stable var _operatorsStable : [Principal] = [];

  private let MAX_SUPPLY : Nat = 100_000;
  private let DEFAULT_ROYALTY : Nat = 250; // 2.5%

  public type MintArgs = {
    collection_id : Text;
    name : Text;
    description : Text;
    artist : Text;
    medium : Medium;
    width_cm : ?Float;
    height_cm : ?Float;
    depth_cm : ?Float;
    year_created : ?Nat;
    certificate_of_authenticity : ?Text;
    physical_location : ?Text;
    attributes : [ArtAttribute];
    assets : [AssetRef];
    royalty_percentage : ?Nat;
  };

  public type Error = {
    #Unauthorized;
    #TokenNotFound;
    #CollectionNotFound;
    #InvalidMetadata;
    #MaxSupplyReached;
    #NotOwner;
    #NotApproved;
    #TransferFailed;
  };

  // --- Collection management ---
  public shared ({ caller }) func createCollection(
    id : Text,
    name : Text,
    description : Text,
    artist : Text,
    total_supply : Nat,
    royalty_percentage : ?Nat
  ) : async Result.Result<Text, Error> {
    if (caller != _owner) return #err(#Unauthorized);

    let royalty = Option.get(royalty_percentage, DEFAULT_ROYALTY);
    let collection : Collection = {
      id;
      name;
      description;
      artist;
      total_supply;
      minted = 0;
      royalty_percentage = royalty;
    };
    TrieMap.put(_collections, Text.equal, Text.hash, id, collection);
    #ok(id);
  };

  public query func getCollection(id : Text) : async ?Collection {
    TrieMap.get(_collections, Text.equal, Text.hash, id);
  };

  public query func listCollections() : async [Collection] {
    Iter.toArray(TrieMap.vals(_collections));
  };

  // --- Mint (artist upload + mint) ---
  public shared ({ caller }) func mint(args : MintArgs) : async Result.Result<Nat, Error> {
    if (_totalSupply >= MAX_SUPPLY) return #err(#MaxSupplyReached);
    if (args.name == "" or args.description == "") return #err(#InvalidMetadata);

    let collection = switch (TrieMap.get(_collections, Text.equal, Text.hash, args.collection_id)) {
      case null { return #err(#CollectionNotFound) };
      case (?c) {
        if (c.minted >= c.total_supply) return #err(#MaxSupplyReached);
        c;
      };
    };

    let tokenId = _nextTokenId;
    let royalty = Option.get(args.royalty_percentage, collection.royalty_percentage);
    let provenance : [ProvenanceRecord] = [{
      event = "mint";
      timestamp = Time.now();
      actor = Principal.toText(caller);
      details = ?"Created by artist";
    }];

    let metadata : RWAMetadata = {
      id = Nat.toText(tokenId);
      name = args.name;
      description = args.description;
      artist = args.artist;
      artist_principal = caller;
      collection = args.collection_id;
      medium = args.medium;
      width_cm = args.width_cm;
      height_cm = args.height_cm;
      depth_cm = args.depth_cm;
      certificate_of_authenticity = args.certificate_of_authenticity;
      physical_location = args.physical_location;
      year_created = args.year_created;
      attributes = args.attributes;
      assets = args.assets;
      provenance;
      royalty_percentage = royalty;
      minted_at = Time.now();
      owner = caller;
    };

    TrieMap.put(_tokens, Nat.equal, Hash.hash, tokenId, metadata);
    _nextTokenId += 1;
    _totalSupply += 1;

    let bal = Option.get(TrieMap.get(_balances, Principal.equal, Principal.hash, caller), 0);
    TrieMap.put(_balances, Principal.equal, Principal.hash, caller, bal + 1);

    let updatedCollection : Collection = {
      collection with
      minted = collection.minted + 1;
    };
    TrieMap.put(_collections, Text.equal, Text.hash, args.collection_id, updatedCollection);

    #ok(tokenId);
  };

  // --- Transfer ---
  public shared ({ caller }) func transfer(
    from : Principal,
    to : Principal,
    token_id : Nat
  ) : async Result.Result<(), Error> {
    switch (TrieMap.get(_tokens, Nat.equal, Hash.hash, token_id)) {
      case null { #err(#TokenNotFound) };
      case (?token) {
        if (token.owner != from) return #err(#NotOwner);
        let allowed = caller == from
          or caller == token.owner
          or Option.get(TrieMap.get(_approvals, Nat.equal, Hash.hash, token_id), Principal.fromText("aaaaa-aa")) == caller;
        if (not allowed) return #err(#NotApproved);

        let updated : RWAMetadata = {
          token with
          owner = to;
          provenance = Array.append(
            token.provenance,
            [{
              event = "transfer";
              timestamp = Time.now();
              actor = Principal.toText(caller);
              details = ?Principal.toText(to);
            }]
          );
        };
        TrieMap.put(_tokens, Nat.equal, Hash.hash, token_id, updated);
        TrieMap.delete(_approvals, Nat.equal, Hash.hash, token_id);

        let fromBal = Option.get(TrieMap.get(_balances, Principal.equal, Principal.hash, from), 0);
        let toBal = Option.get(TrieMap.get(_balances, Principal.equal, Principal.hash, to), 0);
        TrieMap.put(_balances, Principal.equal, Principal.hash, from, fromBal - 1);
        TrieMap.put(_balances, Principal.equal, Principal.hash, to, toBal + 1);

        #ok(());
      };
    };
  };

  // --- ICRC-37 Approvals ---
  public shared ({ caller }) func approve(operator : Principal, token_id : Nat) : async Result.Result<(), Error> {
    switch (TrieMap.get(_tokens, Nat.equal, Hash.hash, token_id)) {
      case null { #err(#TokenNotFound) };
      case (?token) {
        if (token.owner != caller) return #err(#NotOwner);
        TrieMap.put(_approvals, Nat.equal, Hash.hash, token_id, operator);
        #ok(());
      };
    };
  };

  public shared ({ caller }) func revokeApproval(token_id : Nat) : async Result.Result<(), Error> {
    switch (TrieMap.get(_tokens, Nat.equal, Hash.hash, token_id)) {
      case null { #err(#TokenNotFound) };
      case (?token) {
        if (token.owner != caller) return #err(#NotOwner);
        TrieMap.delete(_approvals, Nat.equal, Hash.hash, token_id);
        #ok(());
      };
    };
  };

  public query func getApproval(token_id : Nat) : async ?Principal {
    TrieMap.get(_approvals, Nat.equal, Hash.hash, token_id);
  };

  public shared ({ caller }) func transferFrom(
    from : Principal,
    to : Principal,
    token_id : Nat
  ) : async Result.Result<(), Error> {
    await transfer(from, to, token_id);
  };

  // --- Queries ---
  public query func metadata(token_id : Nat) : async ?RWAMetadata {
    TrieMap.get(_tokens, Nat.equal, Hash.hash, token_id);
  };

  public query func ownerOf(token_id : Nat) : async ?Principal {
    switch (TrieMap.get(_tokens, Nat.equal, Hash.hash, token_id)) {
      case (?t) { ?t.owner };
      case null { null };
    };
  };

  public query func balanceOf(owner : Principal) : async Nat {
    Option.get(TrieMap.get(_balances, Principal.equal, Principal.hash, owner), 0);
  };

  public query func totalSupply() : async Nat {
    _totalSupply;
  };

  public query func tokensByOwner(owner : Principal) : async [Nat] {
    let buf = Buffer.Buffer<Nat>(0);
    for ((id, token) in TrieMap.entries(_tokens)) {
      if (token.owner == owner) buf.add(id);
    };
    Buffer.toArray(buf);
  };

  public query func tokensByCollection(collection_id : Text) : async [Nat] {
    let buf = Buffer.Buffer<Nat>(0);
    for ((id, token) in TrieMap.entries(_tokens)) {
      if (token.collection == collection_id) buf.add(id);
    };
    Buffer.toArray(buf);
  };

  public query func getCanisterInfo() : async {
    total_supply : Nat;
    max_supply : Nat;
    owner : Principal;
  } {
    {
      total_supply = _totalSupply;
      max_supply = MAX_SUPPLY;
      owner = _owner;
    };
  };

  // --- Upgrade ---
  system func preupgrade() {
    _tokensStable := Iter.toArray(TrieMap.entries(_tokens));
    _balancesStable := Iter.toArray(TrieMap.entries(_balances));
    _approvalsStable := Iter.toArray(TrieMap.entries(_approvals));
    _collectionsStable := Iter.toArray(TrieMap.entries(_collections));
    _operatorsStable := Iter.toArray(TrieMap.keys(_operators));
  };

  system func postupgrade() {
    for ((k, v) in _tokensStable.vals()) {
      TrieMap.put(_tokens, Nat.equal, Hash.hash, k, v);
    };
    for ((k, v) in _balancesStable.vals()) {
      TrieMap.put(_balances, Principal.equal, Principal.hash, k, v);
    };
    for ((k, v) in _approvalsStable.vals()) {
      TrieMap.put(_approvals, Nat.equal, Hash.hash, k, v);
    };
    for ((k, v) in _collectionsStable.vals()) {
      TrieMap.put(_collections, Text.equal, Text.hash, k, v);
    };
    for (p in _operatorsStable.vals()) {
      TrieMap.put(_operators, Principal.equal, Principal.hash, p, true);
    };
    _tokensStable := [];
    _balancesStable := [];
    _approvalsStable := [];
    _collectionsStable := [];
    _operatorsStable := [];
  };
};
