import { useState } from "react";

export default function Mint() {
  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [artist, setArtist] = useState("");
  const [collectionId, setCollectionId] = useState("default");
  const [medium, setMedium] = useState("Oil");
  const [status, setStatus] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setStatus("Minting... (connect wallet and configure backend)");
    // Will wire to: await backend.mint({ collection_id, name, description, artist, medium: #Oil, ... })
    setTimeout(() => setStatus("Backend not configured. Run deploy.sh and set VITE_BACKEND_CANISTER_ID"), 1500);
  }

  return (
    <div>
      <h1>Mint RWA Art</h1>
      <p style={{ color: "#888", marginBottom: "2rem" }}>
        Upload digital photo of your physical art and mint as RWA NFT
      </p>

      <form onSubmit={handleSubmit} style={{ maxWidth: 480, display: "flex", flexDirection: "column", gap: "1rem" }}>
        <label>
          Collection ID
          <input
            value={collectionId}
            onChange={(e) => setCollectionId(e.target.value)}
            placeholder="default"
            style={{ display: "block", marginTop: 4, padding: 8, width: "100%", background: "#1a1a1a", border: "1px solid #333", borderRadius: 4, color: "#fff" }}
          />
        </label>
        <label>
          Artwork Name
          <input
            value={name}
            onChange={(e) => setName(e.target.value)}
            required
            placeholder="Untitled #1"
            style={{ display: "block", marginTop: 4, padding: 8, width: "100%", background: "#1a1a1a", border: "1px solid #333", borderRadius: 4, color: "#fff" }}
          />
        </label>
        <label>
          Description
          <textarea
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            required
            rows={3}
            placeholder="Describe the physical artwork..."
            style={{ display: "block", marginTop: 4, padding: 8, width: "100%", background: "#1a1a1a", border: "1px solid #333", borderRadius: 4, color: "#fff" }}
          />
        </label>
        <label>
          Artist Name
          <input
            value={artist}
            onChange={(e) => setArtist(e.target.value)}
            required
            placeholder="Your name"
            style={{ display: "block", marginTop: 4, padding: 8, width: "100%", background: "#1a1a1a", border: "1px solid #333", borderRadius: 4, color: "#fff" }}
          />
        </label>
        <label>
          Medium
          <select
            value={medium}
            onChange={(e) => setMedium(e.target.value)}
            style={{ display: "block", marginTop: 4, padding: 8, width: "100%", background: "#1a1a1a", border: "1px solid #333", borderRadius: 4, color: "#fff" }}
          >
            <option>Oil</option>
            <option>Acrylic</option>
            <option>Watercolor</option>
            <option>Photography</option>
            <option>Sculpture</option>
            <option>Mixed</option>
          </select>
        </label>
        <button
          type="submit"
          style={{ padding: "12px 24px", background: "#6366f1", border: "none", borderRadius: 6, color: "#fff", cursor: "pointer", fontWeight: 600 }}
        >
          Mint RWA NFT
        </button>
        {status && <p style={{ color: "#aaa", fontSize: "0.9rem" }}>{status}</p>}
      </form>
    </div>
  );
}
