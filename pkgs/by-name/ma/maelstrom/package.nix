{
  lib,
  stdenv,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchurl,
  makeDesktopItem,
  SDL2,
  SDL2_net,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  fetchurl,
  makeDesktopItem,
  SDL2,
  SDL2_net,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "maelstrom";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "3.0.7";

  src = fetchurl {
    url = "https://www.libsdl.org/projects/Maelstrom/src/Maelstrom-${finalAttrs.version}.tar.gz";
    sha256 = "0dm0m5wd7amrsa8wnrblkv34sq4v4lglc2wfx8klfkdhyhi06s4k";
  };

  patches = [
    # this fixes a typedef compilation error with gcc-3.x
    ./fix-compilation.patch
    # removes register keyword
    ./c++17-fixes.diff
    # fix build with gcc14
    ./add-maelstrom-netd-include-time.diff
  ];

  buildInputs = [
    SDL2
    SDL2_net
  ];

  postInstall = ''
    mkdir -p $out/bin
    ln -s $out/games/Maelstrom/Maelstrom $out/bin/maelstrom
  '';
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "3.0.7";

  src = fetchurl {
    url = "https://www.libsdl.org/projects/Maelstrom/src/Maelstrom-${finalAttrs.version}.tar.gz";
    sha256 = "0dm0m5wd7amrsa8wnrblkv34sq4v4lglc2wfx8klfkdhyhi06s4k";
  };

  patches = [
    # this fixes a typedef compilation error with gcc-3.x
    ./fix-compilation.patch
    # removes register keyword
    ./c++17-fixes.diff
    # fix build with gcc14
    ./add-maelstrom-netd-include-time.diff
  ];

  buildInputs = [
    SDL2
    SDL2_net
  ];

  postInstall = ''
    mkdir -p $out/bin
    ln -s $out/games/Maelstrom/Maelstrom $out/bin/maelstrom
  '';
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  desktopItems = [
    (makeDesktopItem {
      name = "maelstrom";
      exec = "maelstrom";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      desktopName = "Maelstrom";
      genericName = "Maelstrom";
      comment = "An arcade-style game resembling Asteroids";
      categories = [ "Game" ];
    })
  ];

  meta = {
    description = "Arcade-style game resembling Asteroids";
    mainProgram = "maelstrom";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ tmountain ];
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      desktopName = "Maelstrom";
      genericName = "Maelstrom";
      comment = "An arcade-style game resembling Asteroids";
      categories = [ "Game" ];
    })
  ];

  meta = {
    description = "Arcade-style game resembling Asteroids";
    mainProgram = "maelstrom";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ tmountain ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
