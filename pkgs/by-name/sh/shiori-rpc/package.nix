{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook3,
  makeDesktopItem,
  copyDesktopItems,
  webkitgtk_4_1,
  libayatana-appindicator,
  aws-lc,
  glib,
  xdg-utils,
  ffmpeg,
  wl-clipboard,
  xclip,
  gpu-screen-recorder,
  procps,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "shiori-rpc";
  version = "3.4.0";

  src = fetchFromGitHub {
    owner = "lennmoe";
    repo = "shiori";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NjrCa+zuaONmaR6+4ExjtSQRC9WM+etTiqQlBIUe+2M=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = "src-tauri";
  cargoHash = "sha256-ApVm7aKBbJYeWOCCox6bxtuPkIIafifDazl0T0rIpw4=";
  buildFeatures = [ "tauri/custom-protocol" ];

  # Avoid excessive memory usage when linking WebKit and the embedded UI.
  env.CARGO_PROFILE_RELEASE_LTO = "off";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
    copyDesktopItems
  ];

  buildInputs = [
    webkitgtk_4_1
    aws-lc
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "moe.lenn.shiori";
      desktopName = "Shiori RPC";
      exec = "shiori-rpc";
      icon = "moe.lenn.shiori";
      categories = [ "Utility" ];
    })
  ];

  postInstall = ''
    mv $out/bin/shiori $out/bin/shiori-rpc
    install -Dm644 src-tauri/icons/icon.png \
      $out/share/icons/hicolor/512x512/apps/moe.lenn.shiori.png
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
      --suffix PATH : ${
        lib.makeBinPath [
          glib
          xdg-utils
          ffmpeg
          wl-clipboard
          xclip
          gpu-screen-recorder
          procps
        ]
      }
    )
  '';

  meta = {
    description = "Track visual novel reading and share activity via Discord Rich Presence";
    homepage = "https://github.com/lennmoe/shiori";
    changelog = "https://github.com/lennmoe/shiori/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.ntrop6 ];
    mainProgram = "shiori-rpc";
    platforms = lib.platforms.linux;
  };
})
