const isLocal = import.meta.env.DEV;
const host = isLocal ? "http://localhost:4943" : window.location.origin;

export const DFX_NETWORK = isLocal ? "local" : "ic";
export const HOST = host;
