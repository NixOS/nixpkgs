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
  version = "0.38.3";

  src = fetchFromGitHub {
    owner = "sebadob";
    repo = "rauthy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xjFe4P1YY2s87a65d44AQCTcLSBSjVeOxtgon8TCFuk=";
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
    hash = "sha256-IjYGvzo1XEQMxmxXPi8mzrDZw/oedNMgn+S19yiMPww=";
  };

  cargoHash = "sha256-IlBdiLy8D4Y61Q4SHP6NwnaP21EP2msQ3m1unHUz3qI=";

  # Fetch the FIDO MDS blob from archive.org as it's otherwise unversioned and heavily ratelimited.
  fidoMdsBlob = fetchurl {
    url = "https://web.archive.org/web/20260907230546/https://mds.fidoalliance.org/";
    hash = "sha256-3bbeK2LzurqZC9MS0JHKUzueoZ2u+MXTyt+1SGCQCn4=";
  };

  preBuild = ''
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
