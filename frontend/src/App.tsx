import { BrowserRouter, Routes, Route, Link } from "react-router-dom";
import Gallery from "./pages/Gallery";
import Mint from "./pages/Mint";
import Marketplace from "./pages/Marketplace";

function App() {
  return (
    <BrowserRouter>
      <nav style={{ padding: "1rem 2rem", borderBottom: "1px solid #333", display: "flex", gap: "1.5rem" }}>
        <Link to="/" style={{ color: "#fff", textDecoration: "none" }}>Gallery</Link>
        <Link to="/mint" style={{ color: "#fff", textDecoration: "none" }}>Mint Art</Link>
        <Link to="/marketplace" style={{ color: "#fff", textDecoration: "none" }}>Marketplace</Link>
      </nav>
      <main style={{ padding: "2rem", maxWidth: 1200, margin: "0 auto" }}>
        <Routes>
          <Route path="/" element={<Gallery />} />
          <Route path="/mint" element={<Mint />} />
          <Route path="/marketplace" element={<Marketplace />} />
        </Routes>
      </main>
    </BrowserRouter>
  );
}

export default App;
