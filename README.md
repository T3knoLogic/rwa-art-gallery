# RWA Art Gallery

**Repository**: [github.com/T3knoLogic/rwa-art-gallery](https://github.com/T3knoLogic/rwa-art-gallery)

RWA (Real World Asset) certified Art Gallery for physical artists. Artists upload digital photos of physical art and mint them as RWA NFTs on Internet Computer (ICRC-37) and Hedera (HIP-412). Built for Web3 marketplace with multi-wallet support.

## Architecture

- **Backend**: Motoko canisters on Internet Computer
- **RWA NFT**: ICRC-37 compliant NFT canister for physical art
- **Marketplace**: List, purchase, transfer, auction
- **Gallery**: Virtual 3D gallery (Unreal Engine Phase 3+)

## Quick Start

### Prerequisites

- [dfx](https://internetcomputer.org/docs/current/developer-docs/setup/install) (IC SDK) — install in WSL2 Ubuntu
- Node.js 18+ (for frontend)

### Local Development

```bash
# 1. Deploy backend (WSL2 Ubuntu recommended)
cd backend
chmod +x deploy.sh
./deploy.sh

# 2. Set canister ID for frontend
cd ../frontend
echo "VITE_BACKEND_CANISTER_ID=$(cd ../backend && dfx canister id rwa-gallery-backend)" > .env.local

# 3. Install and run frontend
npm install
npm run dev
```

Open http://localhost:5173 for the frontend. To deploy the frontend to the IC or local asset canister:

```bash
cd backend
npm run generate  # or: dfx generate
cd ../frontend && npm run build
dfx deploy frontend
```

### Test URLs

- Local frontend (dev): http://localhost:5173
- Candid (backend): `http://localhost:4943/?canisterId=<rwa_gallery_backend_id>`

## Project Structure

```
rwa-art-gallery/
├── backend/                    # Motoko canisters
│   ├── src/
│   │   ├── rwa_nft.mo          # RWA NFT (ICRC-37 style)
│   │   ├── rwa_marketplace.mo  # Marketplace
│   │   ├── rwa_gallery_backend.mo # Main API
│   │   └── rwa_interfaces.mo   # Shared types
│   ├── deploy.sh               # Deploy script
│   └── dfx.json
├── frontend/                   # React + Vite
│   └── src/
│       ├── pages/Gallery.tsx
│       ├── pages/Mint.tsx
│       └── pages/Marketplace.tsx
└── README.md
```

## Standards

- **ICP**: ORIGYN ICRC-7/ICRC-37 (approvals, certified history)
- **Hedera**: HIP-412 NFT metadata (Phase 2)

## License

All Rights Reserved T3kNo-Logic 2025
