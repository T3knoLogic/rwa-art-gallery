#!/usr/bin/env bash
# Deploy RWA Art Gallery backend canisters
# Run from backend/ with dfx in PATH (WSL2 Ubuntu recommended)

set -e

echo "Starting local replica..."
dfx start --background --clean 2>/dev/null || true

echo "Deploying RWA NFT canister..."
dfx deploy rwa-nft

NFT_ID=$(dfx canister id rwa-nft)
echo "RWA NFT canister ID: $NFT_ID"

echo "Deploying RWA Marketplace canister..."
dfx deploy rwa-marketplace --argument "(principal \"$NFT_ID\")"

MP_ID=$(dfx canister id rwa-marketplace)
echo "RWA Marketplace canister ID: $MP_ID"

echo "Deploying RWA Gallery Backend canister..."
dfx deploy rwa-gallery-backend --argument "(principal \"$NFT_ID\", principal \"$MP_ID\")"

echo ""
echo "=== Deployment complete ==="
echo "NFT:          $NFT_ID"
echo "Marketplace:  $MP_ID"
echo "Backend:      $(dfx canister id rwa-gallery-backend)"
echo ""
echo "Generate frontend bindings: dfx generate"
