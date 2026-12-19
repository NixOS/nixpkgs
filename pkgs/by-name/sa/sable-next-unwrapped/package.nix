{
  lib,
  stdenv,
  fetchFromForgejo,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpmBuildHook,
  pnpm_12,
  nodejs-slim,
  rustPlatform,
  cargo,
  rustc,
  binaryen,
  lld,
  wasm-bindgen-cli_0_2_130,
  llvmPackages,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  pname = "sable-next-unwrapped";
  version = "26.12.2";

  src = fetchFromForgejo {
    domain = "git.sable.moe";
    owner = "SableClient";
    repo = "sable-next";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0xf22GLsgU1ybTClqwzQmNgXhQvCNLRAn5927NObsBQ=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = "sha256-OYIynqOsGq1ulkrYvJtwdhhFgViDgYPK5bAyJyMZLtQ=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-YCedJHkanHaOhQa0c9W0A36GO3UjVdeX1xivyX25cQU=";
  };

  nativeBuildInputs = [
    binaryen
    # links the wasm module
    lld
    nodejs-slim
    pnpm_12
    pnpmConfigHook
    pnpmBuildHook
    rustPlatform.cargoSetupHook
    cargo
    rustc
    wasm-bindgen-cli_0_2_130
  ];

  env = {
    # we need an unwrapped clang/llvm-ar to build for target wasm32
    CC_wasm32_unknown_unknown = lib.getExe llvmPackages.clang-unwrapped;
    AR_wasm32_unknown_unknown = lib.getExe' llvmPackages.bintools-unwrapped "llvm-ar";
    VITE_APP_VERSION = finalAttrs.version;
    SABLE_BUILD_FLAVOR = "stable";
    # no sourcemaps, they're about a third of the output and only useful with sentry
    SABLE_FOSS = "1";
  };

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
      fugi
      lashakamadadze
    ];
  };
})
