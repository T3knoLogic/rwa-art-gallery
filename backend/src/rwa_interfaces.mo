/// Shared interfaces for RWA Art Gallery canisters

import Principal "mo:base/Principal";
import Result "mo:base/Result";

module RWAInterfaces {

  public type NFTError = {
    #Unauthorized;
    #TokenNotFound;
    #CollectionNotFound;
    #InvalidMetadata;
    #MaxSupplyReached;
    #NotOwner;
    #NotApproved;
    #TransferFailed;
  };

  public type NFTInterface = actor {
    transfer : shared (Principal, Principal, Nat) -> async Result.Result<(), NFTError>;
    transferFrom : shared (Principal, Principal, Nat) -> async Result.Result<(), NFTError>;
    ownerOf : query (Nat) -> async ?Principal;
    metadata : query (Nat) -> async ?RWAInterfaces.RWAMetadata;
  };

  public type ArtAttribute = {
    trait_type : Text;
    value : Text;
    display_type : ?Text;
  };

  public type AssetRef = {
    library_id : Text;
    title : Text;
    location : Text;
    content_type : Text;
    content_hash : Text;
    size : Nat;
    sort : Nat;
  };

  public type ProvenanceRecord = {
    event : Text;
    timestamp : Int;
    actor : Text;
    details : ?Text;
  };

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

  public type RWAMetadata = {
    id : Text;
    name : Text;
    description : Text;
    artist : Text;
    artist_principal : Principal;
    collection : Text;
    medium : Medium;
    width_cm : ?Float;
    height_cm : ?Float;
    depth_cm : ?Float;
    certificate_of_authenticity : ?Text;
    physical_location : ?Text;
    year_created : ?Nat;
    attributes : [ArtAttribute];
    assets : [AssetRef];
    provenance : [ProvenanceRecord];
    royalty_percentage : Nat;
    minted_at : Int;
    owner : Principal;
  };

  public type Listing = {
    id : Text;
    token_id : Nat;
    seller : Principal;
    price_e8s : Nat;
    available : Bool;
    created_at : Int;
    expires_at : ?Int;
    description : ?Text;
  };

  public type OrderStatus = {
    #Pending;
    #Paid;
    #Transferred;
    #Completed;
    #Cancelled;
    #Failed;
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

  public type MarketplaceError = {
    #Unauthorized;
    #ListingNotFound;
    #NotAvailable;
    #InsufficientFunds;
    #TransferFailed;
    #InvalidPrice;
    #Expired;
  };

  public type MarketplaceInterface = actor {
    createListing : shared (Nat, Nat, ?Text, ?Int) -> async Result.Result<Text, MarketplaceError>;
    purchase : shared (Text) -> async Result.Result<Text, MarketplaceError>;
    getListing : query (Text) -> async ?Listing;
    getAvailableListings : query () -> async [Listing];
    getAllListings : query () -> async [Listing];
    getListingsBySeller : query (Principal) -> async [Listing];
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

  public type NFTBackendInterface = actor {
    createCollection : shared (Text, Text, Text, Text, Nat, ?Nat) -> async Result.Result<Text, NFTError>;
    getCollection : query (Text) -> async ?Collection;
    listCollections : query () -> async [Collection];
    mint : shared (MintArgs) -> async Result.Result<Nat, NFTError>;
    metadata : query (Nat) -> async ?RWAMetadata;
    tokensByOwner : query (Principal) -> async [Nat];
    tokensByCollection : query (Text) -> async [Nat];
    totalSupply : query () -> async Nat;
  };
};

