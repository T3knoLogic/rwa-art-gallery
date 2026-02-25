import { useState, useEffect } from "react";

export default function Gallery() {
  const [collections, setCollections] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    loadData();
  }, []);

  async function loadData() {
    setLoading(true);
    setError(null);
    try {
      // Will be wired to backend once declarations are generated
      const backendId = import.meta.env.VITE_BACKEND_CANISTER_ID;
      if (!backendId) {
        setError("Configure VITE_BACKEND_CANISTER_ID. Run: cd backend && ./deploy.sh");
        setCollections([]);
        return;
      }
      // Placeholder - real implementation uses createBackend().listCollections()
      setCollections([]);
    } catch (e) {
      setError(String(e));
    } finally {
      setLoading(false);
    }
  }

  return (
    <div>
      <h1>RWA Art Gallery</h1>
      <p style={{ color: "#888", marginBottom: "2rem" }}>
        Physical art certified as RWA NFTs on Internet Computer (ICRC-37)
      </p>

      {loading && <p>Loading...</p>}
      {error && <p style={{ color: "#f66" }}>{error}</p>}
      {!loading && !error && collections.length === 0 && (
        <p style={{ color: "#888" }}>No collections yet. Mint your first piece to get started.</p>
      )}

      {collections.length > 0 && (
        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(280px, 1fr))", gap: "1.5rem" }}>
          {collections.map((c) => (
            <div key={c.id} style={{ border: "1px solid #333", borderRadius: 8, padding: "1rem" }}>
              <h3>{c.name}</h3>
              <p>{c.description}</p>
              <p style={{ color: "#888", fontSize: "0.9rem" }}>by {c.artist}</p>
              <p>Minted: {c.minted} / {c.total_supply}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
