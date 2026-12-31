{
  lib,
  fetchFromGitHub,
  _86box,
  alsa-lib,
  bzip2,
  cargo-tauri,
  dosbox-staging,
  dosbox-x,
  fetchPnpmDeps,
  glib-networking,
  gst_all_1,
  jq,
  moreutils,
  nix-update-script,
  nodejs,
  openssl,
  pkg-config,
  pnpmConfigHook,
  pnpm_11,
  rustPlatform,
  sqlite,
  webkitgtk_4_1,
  which,
  wrapGAppsHook3,
  xdg-utils,
  xz,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "exodium";
  version = "0.17.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tvollstaedt";
    repo = "exodium";
    tag = "v${finalAttrs.version}";
    hash = "sha256-egIk1J3sAjDNbS37Uye7AU3CkPmHj1TjCMsJ593BB/E=";
  };

  postPatch = ''
    jq '
      .bundle.createUpdaterArtifacts = false |
      .plugins.updater.endpoints = [ ] |
      del(.bundle.externalBin) |
      .bundle.resources |= with_entries(select(.key | startswith("resources/dosbox-") | not))
    ' src-tauri/tauri.conf.json | sponge src-tauri/tauri.conf.json
  '';

  nativeBuildInputs = [
    cargo-tauri.hook
    jq
    moreutils
    nodejs
    pkg-config
    pnpmConfigHook
    pnpm_11
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    bzip2
    glib-networking
    gst_all_1.gst-libav
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    openssl
    sqlite
    webkitgtk_4_1
    xz
    zstd
  ];

  cargoHash = "sha256-8vqFdapxWOqUU97xG8w9Tq1xectNS1Ni/dHU4wecf0I=";

  postCheck = ''
    pnpm run typecheck
    pnpm run test
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix PATH : ${
        lib.makeBinPath [
          _86box
          dosbox-staging
          dosbox-x
          gst_all_1.gstreamer
          which
          xdg-utils
        ]
      }
    )
  '';

  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoRoot = "src-tauri";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 5;
    hash = "sha256-Xjk7OYHJnYCqpkbzPDyGDeGLNwAWaqojb0wa9nSWHvs=";
    pnpm = pnpm_11;
  };

  passthru.updateScript = nix-update-script { extraArgs = [ "--version-regex=v(.*)" ]; };

  meta = {
    description = "Launcher for the eXoDOS retro game collections";
    homepage = "https://github.com/tvollstaedt/exodium";
    changelog = "https://github.com/tvollstaedt/exodium/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
    mainProgram = "exodium";
  };
})
