import { AuthClient } from "@dfinity/auth-client";
import { HttpAgent } from "@dfinity/agent";
import { HOST } from "./config";

let authClient: AuthClient | null = null;

export async function getAuthClient(): Promise<AuthClient> {
  if (!authClient) {
    authClient = await AuthClient.create();
  }
  return authClient!;
}

export async function getAgent() {
  const client = await getAuthClient();
  const identity = await client.getIdentity();
  return new HttpAgent({ host: HOST, identity });
}

/**
 * Create backend actor. Requires:
 * 1. Run: cd backend && dfx generate
 * 2. Set VITE_BACKEND_CANISTER_ID in .env
 * 3. Import: import { createActor } from "../../backend/.dfx/local/canisters/rwa_gallery_backend";
 */
export function getBackendCanisterId(): string {
  return import.meta.env.VITE_BACKEND_CANISTER_ID || "";
}
