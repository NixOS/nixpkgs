{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  copyDesktopItems,
  libicns,
  makeDesktopItem,
  makeWrapper,
  pkg-config,
  physfs,
  sdl3,
  sdl3-net,
  writeText,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "maelstrom";
  version = "4.0.2";

  src = fetchFromGitHub {
    owner = "libsdl-org";
    repo = "Maelstrom";
    tag = "release-${finalAttrs.version}";
    fetchSubmodules = true;
    # Only external/physfs/extras is needed, the Steamworks SDK is unfree
    postFetch = ''
      rm -r $out/external/{SDL,SDL_net,SteamworksSDK}
    '';
    hash = "sha256-jADK5YgHf+5bbgseqY6wcqHdGukjRvVXVt4SOe55EQg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libicns
    makeWrapper
  ];

  buildInputs = [
    physfs
    sdl3
    sdl3-net
  ];

  cmakeFlags = [
    (lib.cmakeBool "STANDALONE_INSTALL" false)
    (lib.cmakeBool "STEAM" false)
    (lib.cmakeBool "USE_VENDORED_PHYSFS" false)
    (lib.cmakeBool "USE_VENDORED_SDL" false)
    (lib.cmakeBool "USE_VENDORED_SDL_NET" false)
  ];

  postInstall =
    let
      # Same values as in upstream's Xcode project
      infoPlist = writeText "Info.plist" (
        lib.generators.toPlist { escape = true; } {
          CFBundleExecutable = "Maelstrom";
          CFBundleIconFile = "Maelstrom";
          CFBundleIdentifier = "org.libsdl.Maelstrom";
          CFBundleInfoDictionaryVersion = "6.0";
          CFBundleName = "Maelstrom";
          CFBundlePackageType = "APPL";
          CFBundleShortVersionString = finalAttrs.version;
          CFBundleVersion = finalAttrs.version;
          LSApplicationCategoryType = "public.app-category.arcade-games";
          LSMinimumSystemVersion = stdenv.hostPlatform.darwinMinVersion;
          NSBluetoothAlwaysUsageDescription = "Maelstrom would like to use Bluetooth controllers for input.";
          NSHighResolutionCapable = true;
          NSLocalNetworkUsageDescription = "Maelstrom can play with other players on the local network.";
        }
      );
    in
    lib.optionalString stdenv.hostPlatform.isLinux ''
      mv $out/bin/Maelstrom $out/bin/maelstrom

      for size in 16 32 64 128 256 512; do
        install -Dm644 ../Xcode/Assets.xcassets/AppIcon.appiconset/icon-$size.png \
          $out/share/icons/hicolor/''${size}x$size/apps/maelstrom.png
      done
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      contents=$out/Applications/Maelstrom.app/Contents
      install -Dm644 ${infoPlist} $contents/Info.plist
      mkdir -p $contents/{MacOS,Resources}
      png2icns $contents/Resources/Maelstrom.icns \
        ../Xcode/Assets.xcassets/AppIcon.appiconset/icon-{16,32,128,256,512,1024}.png
      mv $out/bin/Maelstrom $contents/MacOS/
      makeWrapper $contents/MacOS/Maelstrom $out/bin/maelstrom
    '';

  desktopItems = [
    (makeDesktopItem {
      name = "maelstrom";
      exec = "maelstrom";
      icon = "maelstrom";
      desktopName = "Maelstrom";
      comment = finalAttrs.meta.description;
      categories = [
        "Game"
        "ArcadeGame"
      ];
    })
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^release-([0-9.]+)$"
    ];
  };

  meta = {
    description = "Arcade-style game resembling Asteroids";
    homepage = "https://github.com/libsdl-org/Maelstrom";
    changelog = "https://github.com/libsdl-org/Maelstrom/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      zlib
      cc-by-30 # artwork
    ];
    maintainers = with lib.maintainers; [
      iedame
      tmountain
    ];
    mainProgram = "maelstrom";
    platforms = lib.platforms.unix;
  };
})
