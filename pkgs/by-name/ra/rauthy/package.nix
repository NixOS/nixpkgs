{
  lib,
  fetchurl,
  fetchFromGitHub,
  fetchNpmDeps,
  rustPlatform,
  npmHooks,
  nodejs,
  nix-update-script,
  pkg-config,
  wasm-pack,
  wasm-bindgen-cli_0_2_130,
  aws-lc,
  binaryen,
  lld,
  rust-jemalloc-sys-unprefixed,
  sqlite,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rauthy";
  version = "0.38.4";

  src = fetchFromGitHub {
    owner = "sebadob";
    repo = "rauthy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CgBmIIOvvd8ZU6MfTjGvGWkfU1W8NM0g9Qy3I7/jx50=";
  };

  nativeBuildInputs = [
    binaryen
    lld
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    wasm-bindgen-cli_0_2_130
    wasm-pack
  ];

  buildInputs = [
    aws-lc
    rust-jemalloc-sys-unprefixed
    sqlite
    zstd
  ];

  npmRoot = "frontend";

  npmDeps = fetchNpmDeps {
    src = "${finalAttrs.src}/frontend";
    hash = "sha256-h6L+BXmGyaeQrUvcZLHo0ovDhFGI8qkmhmgVrX1xHmI=";
  };

  cargoHash = "sha256-oxW7nID5zglCJqqur2oBnQ63uLciM9MHClf5x6zAOig=";
  cargoBuildFlags = [ "--package=rauthy" ];

  # Fetch the FIDO MDS blob from archive.org as it's otherwise unversioned and heavily ratelimited.
  fidoMdsBlob = fetchurl {
    url = "https://web.archive.org/web/20260907230546/https://mds.fidoalliance.org/";
    hash = "sha256-3bbeK2LzurqZC9MS0JHKUzueoZ2u+MXTyt+1SGCQCn4=";
  };

  preBuild = ''
    # Generate the translation bundles before building the frontend and server.
    cargo run --offline --locked -p rauthy-i18n-prep --features rauthy-i18n/__i18n-prep

    pushd src/wasm-modules
    wasm-pack build -d ../../frontend/src/wasm/spow --no-pack --out-name spow --features spow
    wasm-pack build -d ../../frontend/src/wasm/md --no-pack --out-name md --features md
    popd
    pushd "$npmRoot"
    npm run build
    popd
    # This is embedded in the release binary, so we build it from the fetched blob.
    # Tool built with the debug profile to match upstream.
    cargo run --offline --locked --jobs "$NIX_BUILD_CORES" --profile dev --bin fido-mds-prep -- \
        --source ${finalAttrs.fidoMdsBlob} --out assets/fido_mds/dataset.bin
  '';

  # Tests fail and appear unmaintained upstream.
  doCheck = false;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    mainProgram = "rauthy";
    description = "Single Sign-On Identity & Access Management via OpenID Connect, OAuth 2.0 and PAM";
    homepage = "https://github.com/sebadob/rauthy";
    changelog = "https://github.com/sebadob/rauthy/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      angelodlfrtr
      ungeskriptet
      asleepyskye
    ];
  };
})
