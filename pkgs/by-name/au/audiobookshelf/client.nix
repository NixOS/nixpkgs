{
  fetchFromGitHub,
  routerBasePath,
  nodejs,

  stdenv,
  fetchPnpmDeps,
  pnpm,
  pnpmConfigHook,
  pnpmBuildHook,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "audiobookshelf-client";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "audiobookshelf";
    repo = "audiobookshelf-client-react";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AgS5IWV6s8KQGlZI/a+k9a+GHz8QaZ4YacbG/DaWBEs=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpmBuildHook
    pnpm
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-Wj4ExP3aisdaZo0JKeLhGFa4HknfFAxRaQsneTJjp3o=";
  };

  env = {
    NEXT_TELEMETRY_DISABLED = "1";
    ROUTER_BASE_PATH = routerBasePath;
  };

  installPhase = ''
    runHook preInstall
    pnpm assemble-runtime
    mv dist/client-react "$out"
    # Apply the base path before the client enters the read-only store.
    cd "$out"
    node -e 'require("./next.config.mjs").default(require("next/constants").PHASE_PRODUCTION_SERVER)'
    rm -r .next/abs-base-path-snapshot
    runHook postInstall
  '';
})
