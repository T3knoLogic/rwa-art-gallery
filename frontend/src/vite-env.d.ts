/// <reference types="vite/client" />

interface ImportMetaEnv {
  readonly VITE_BACKEND_CANISTER_ID: string;
  readonly VITE_II_URL: string;
}

interface ImportMeta {
  readonly env: ImportMetaEnv;
}
