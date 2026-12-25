{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchurl,
  stdenv,

  bun,
  cargo-tauri,
  cmake,
  git,
  nodejs,
  pkg-config,
  wrapGAppsHook3,
  writableTmpDirAsHomeHook,

  alsa-lib,
  dbus,
  glib,
  pango,
  webkitgtk_4_1,
}:
let
  sources = lib.importJSON ./sources.json;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pob-redux";
  version = lib.removePrefix "v" sources.src.tag;
  src = fetchFromGitHub sources.src;

  nodeModules = stdenv.mkDerivation {
    pname = "${finalAttrs.version}-node_modules";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      bun install \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r node_modules $out/node_modules

      runHook postInstall
    '';

    outputHash = sources.nodeModules.${stdenv.hostPlatform.system};
    outputHashMode = "recursive";
  };

  __structuredAttrs = true;

  inherit (sources) cargoHash;

  nativeBuildInputs = [
    bun
    cargo-tauri.hook
    cmake
    git
    nodejs
    pkg-config
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    dbus
    glib
    pango
    webkitgtk_4_1
  ];

  dontUseCmakeConfigure = true;

  env = {
    # Prevent the tests from prompting for a keyring.
    CI = "true";
  };

  postPatch = ''
    substituteInPlace project.inlang/settings.json ${
      lib.concatMapStringsSep " " (m: "--replace-fail ${m.url} ${m}") (map fetchurl sources.inlangModules)
    }

    substituteInPlace src-tauri/tauri.conf.json \
      --replace-fail '"createUpdaterArtifacts": true' '"createUpdaterArtifacts": false'

    cp -r ${finalAttrs.nodeModules}/node_modules .
    patchShebangs node_modules
  '';

  preBuild = ''
    # Bypass the fetching of pob(2) sources by pulling them through Nix.
    cp -R ${fetchFromGitHub sources.poe2} ../PathOfBuilding-PoE2
    cp -R ${fetchFromGitHub sources.poe1} ../PathOfBuilding
    chmod -R u+w ../PathOfBuilding-PoE2 ../PathOfBuilding

    # Nix doesn't provide .git in sources so the commit hash will fail.
    cargo run -p pob-sync -- \
      --game poe2 \
      --tree-assets \
      --allow-commit-mismatch
    cargo run -p pob-sync -- \
      --game poe1 \
      --tree-assets \
      --allow-commit-mismatch
  '';

  preCheck = ''
    # The item_db test executable can abort after reporting all tests passed.
    rm crates/pob-engine/tests/item_db.rs
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Modern Path of Building UI for Path of Exile 1 and 2";
    homepage = "https://github.com/pobredux/pob-redux";
    mainProgram = "pob-redux";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ bddvlpr ];
  };
})
