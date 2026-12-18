{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  replaceVars,
  nix-update-script,

  # build-time
  binaryen,
  cargo-tauri,
  lld,
  pkg-config,
  wasm-bindgen-cli_0_2_100,
  wrapGAppsHook3,

  # run-time
  atk,
  cairo,
  gdk-pixbuf,
  glib,
  gtk3,
  libsoup_3,
  openssl,
  pango,
  webkitgtk_4_1,
  zstd,
}:

# NOTE: This project uses the MoonZoon Rust full-stack framework which isn't
# available in Nixpkgs, yet. Currently, it's easier to replicate what it's
# doing in the build than try to package it given that it requires lot of
# patching to work with Nix.

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "novy-wave";
  version = "0.2.1";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "NovyWave";
    repo = "NovyWave";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tFSOEeRHkEfgiYfkAv6+ElHFn5vmJdq+d8Rzb+dqDGQ=";
  };

  cargoHash = "sha256-8TT+UMX1SklMf39GAjYb0oTh0hMXj/wbIv5CoS9oR5g=";

  patchPhase = ''
    # disable to skip private key requirement
    substituteInPlace src-tauri/tauri.conf.json \
      --replace-fail \
        '"createUpdaterArtifacts": true,' \
        '"createUpdaterArtifacts": false,'

    substituteInPlace src-chrome/src/main.rs \
      --replace-fail '#!/usr/bin/env bash' '#!${stdenv.shell}'
  '';

  nativeBuildInputs = [
    binaryen # provides wasm-opt for optimization
    cargo-tauri.hook
    lld
    pkg-config
    wasm-bindgen-cli_0_2_100 # match with upstream's version, if possible
    wrapGAppsHook3
  ];

  buildInputs = [
    atk
    cairo
    gdk-pixbuf
    glib
    gtk3
    libsoup_3
    openssl
    pango
    webkitgtk_4_1 # required by tauri
    zstd
  ];

  env = {
    ZSTD_SYS_USE_PKG_CONFIG = true;
    NOVYWAVE_PLATFORM = "TAURI";
    FRONTEND_BUILD_ID = "1";
    # Follow what upstream sets, see:
    # - https://github.com/NovyWave/NovyWave/blob/c8d16adfe9/Makefile.toml#L507
    # - https://github.com/MoonZoon/MoonZoon/blob/19c6cf6b4d/crates/mzoon/src/set_env_vars.rs
    CACHE_BUSTING = "true";
    FRONTEND_DIST = "true";
    COMPRESSED_PKG = "false";
  };

  preBuild = ''
    # Build the WASM frontend, mirroring MoonZoon
    # https://github.com/MoonZoon/MoonZoon/blob/19c6cf6b4d/crates/mzoon/src/build_frontend.rs#L203-L206
    CARGO_PROFILE_RELEASE_OPT_LEVEL=z \
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS=1 \
    CARGO_PROFILE_RELEASE_LTO=true \
      cargo build --offline --release --bin frontend --target wasm32-unknown-unknown

    # https://github.com/MoonZoon/MoonZoon/blob/19c6cf6b4d/crates/mzoon/src/wasm_bindgen.rs#L73
    wasm-bindgen --target web --no-typescript --weak-refs \
      --out-dir frontend/pkg \
      target/wasm32-unknown-unknown/release/frontend.wasm

    # https://github.com/MoonZoon/MoonZoon/blob/19c6cf6b4d/crates/mzoon/src/wasm_opt.rs#L64
    wasm-opt -Oz --enable-reference-types \
      frontend/pkg/frontend_bg.wasm \
      --output frontend/pkg/frontend_bg.wasm

    # Build the embedded backend binary
    mkdir -p backend/private
    cargo build --offline --release --bin backend
    printf '%s' "$FRONTEND_BUILD_ID" > backend/private/build_id

    if [ -d frontend/pkg/snippets ]; then
      mv frontend/pkg/snippets "frontend/pkg/snippets_''${FRONTEND_BUILD_ID}"
      substituteInPlace frontend/pkg/frontend.js \
        --replace-fail \
          "from './snippets/" \
          "from './snippets_''${FRONTEND_BUILD_ID}/"
    fi

    mv frontend/pkg/frontend.js "frontend/pkg/frontend_''${FRONTEND_BUILD_ID}.js"
    mv frontend/pkg/frontend_bg.wasm "frontend/pkg/frontend_bg_''${FRONTEND_BUILD_ID}.wasm"
    printf '%s' "$FRONTEND_BUILD_ID" > frontend/pkg/build_id

    # Assemble the frontend resources
    rm -rf frontend_dist/_api _api
    mkdir -p frontend_dist/_api
    cp -r frontend/pkg frontend_dist/_api/pkg
    cp -r public frontend_dist/_api/public
    cp -r frontend_dist/_api _api

    # - https://github.com/MoonZoon/MoonZoon/blob/19c6cf6b4d/crates/moon/src/frontend.rs#L71-L174
    # - https://github.com/MoonZoon/MoonZoon/blob/19c6cf6b4d/crates/mzoon/src/frontend_dist.rs#L49-L56
    cp --no-preserve=mode \
      ${replaceVars ./index.html { inherit (finalAttrs.env) FRONTEND_BUILD_ID; }} \
      frontend_dist/index.html
  '';

  checkFlags = lib.optionals (!stdenv.hostPlatform.isWasm) [
    "--skip=selected_variables::tests::regrouping_enforces_single_group_membership"
    "--skip=selected_variables::tests::removing_variable_drops_small_groups"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Waveform viewer for VCD, FST, and GHW files";
    homepage = "https://github.com/NovyWave/NovyWave";
    changelog = "https://github.com/NovyWave/NovyWave/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    mainProgram = "novywave";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
