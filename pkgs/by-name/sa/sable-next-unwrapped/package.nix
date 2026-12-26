{
  lib,
  stdenv,
  fetchFromForgejo,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_12,
  nodejs-slim_26,
  rustPlatform,
  nix-update-script,
  sable-next-wasm,
}:

let
  pnpm = pnpm_12;
  nodejs = nodejs-slim_26;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "sable-next-unwrapped";
  version = "26.12.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromForgejo {
    domain = "git.sable.moe";
    owner = "SableClient";
    repo = "sable-next";
    tag = "v${finalAttrs.version}";
    hash = "sha256-J88f+frvZQB99vqD3DnMjZ+6In4iaTA2F1mB2VFLhSA=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-j901BNA/CR0BGdYZ6P4RaURLhBPir/lC8Y9aNY0PGhU=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-R78oHJoICUvvS6F3qkMRV+U5sqdqO4Q1hJbSI6i6q7E=";
  };

  nativeBuildInputs = [
    pnpm
    pnpmConfigHook
    nodejs
  ];

  env = {
    VITE_APP_VERSION = finalAttrs.version;
    SABLE_BUILD_FLAVOR = "stable";
    # no sourcemaps, they're about a third of the output and only useful with sentry
    SABLE_FOSS = "1";
  };

  buildPhase = ''
    runHook preBuild

    mkdir -p src/generated/wasm
    cp -r --no-preserve=mode ${sable-next-wasm}/. src/generated/wasm/

    pnpm exec vite build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -r dist $out

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Matrix web client with a Rust core and a Svelte interface";
    homepage = "https://git.sable.moe/SableClient/sable-next";
    changelog = "https://git.sable.moe/SableClient/sable-next/src/tag/${finalAttrs.src.tag}/CHANGELOG.md";
    license =
      with lib.licenses;
      AND [
        agpl3Plus
        cc-by-40
      ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      bartoostveen
      fugi
      lashakamadadze
    ];
  };
})
