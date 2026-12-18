{
  lib,
  fetchFromGitHub,
  fetchNpmDeps,
  rustPlatform,
  npmHooks,
  nix-update-script,
  alsa-lib,
  aws-lc,
  cacert,
  cargo-tauri,
  cmake,
  desktop-file-utils,
  dbus,
  glib-networking,
  gst_all_1,
  gtk3,
  libayatana-appindicator,
  librsvg,
  nodejs,
  pkg-config,
  sqlite,
  webkitgtk_4_1,
  wrapGAppsHook3,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "psysonic";
  version = "1.57.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Psysonic";
    repo = "psysonic";
    tag = "app-v${finalAttrs.version}";
    hash = "sha256-gRgRxfLx3ENHLTqK6w+qPaWigm1IGasSWgb05ZMeFNM=";
  };

  cargoHash = "sha256-YuwQpb2cOQ4IB9tIdJcPDpki15oRLS3k99JxPTzxrHY=";
  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    hash = "sha256-pt3tCBXaNeQSYXWI+Bmqk/VfyDdXbwbSmKBZoV4gBCk=";
  };

  postPatch = ''
    # libappindicator-sys loads AppIndicator with dlopen, so the dependency
    # cannot be discovered and patched automatically.
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail \
        "libayatana-appindicator3.so.1" \
        "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  nativeCheckInputs = [ cacert ];
  nativeBuildInputs = [
    cargo-tauri.hook
    cmake
    desktop-file-utils
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    wrapGAppsHook3
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    alsa-lib
    aws-lc
    dbus
    glib-networking
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gtk3
    libayatana-appindicator
    librsvg
    sqlite
    webkitgtk_4_1
    zstd
  ];

  env = {
    VITE_LASTFM_API_KEY = "";
    VITE_LASTFM_API_SECRET = "";
  };

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    grep -qaF \
      '${libayatana-appindicator}/lib/libayatana-appindicator3.so.1' \
      $out/bin/.psysonic-wrapped

    runHook postInstallCheck
  '';

  postInstall = ''
    desktop-file-validate "$out/share/applications/Psysonic.desktop"
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "app-v(.*)"
    ];
  };

  meta = {
    description = "Desktop music player for Subsonic-compatible servers";
    homepage = "https://github.com/Psysonic/psysonic";
    changelog = "https://github.com/Psysonic/psysonic/blob/app-v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    mainProgram = "psysonic";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ andrewzah ];
  };
})
