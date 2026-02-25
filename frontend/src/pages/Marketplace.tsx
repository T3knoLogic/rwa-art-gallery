import { useState, useEffect } from "react";

export default function Marketplace() {
  const [listings, setListings] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadListings();
  }, []);

  async function loadListings() {
    setLoading(true);
    // Will wire to backend.getAvailableListings()
    setListings([]);
    setLoading(false);
  }

  return (
    <div>
      <h1>Marketplace</h1>
      <p style={{ color: "#888", marginBottom: "2rem" }}>
        Buy and sell RWA art. Connect your wallet to list or purchase.
      </p>

      {loading && <p>Loading listings...</p>}
      {!loading && listings.length === 0 && (
        <p style={{ color: "#888" }}>No listings yet. Mint art first, then list it for sale.</p>
      )}

      {listings.length > 0 && (
        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(260px, 1fr))", gap: "1.5rem" }}>
          {listings.map((l) => (
            <div key={l.id} style={{ border: "1px solid #333", borderRadius: 8, padding: "1rem" }}>
              <p>Token #{l.token_id}</p>
              <p style={{ fontWeight: 600 }}>{(Number(l.price_e8s) / 1e8).toFixed(4)} ICP</p>
              <button
                style={{ marginTop: 8, padding: "8px 16px", background: "#22c55e", border: "none", borderRadius: 4, color: "#fff", cursor: "pointer" }}
              >
                Purchase
              </button>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
