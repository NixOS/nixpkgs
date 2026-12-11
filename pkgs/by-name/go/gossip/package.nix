{
  cmake,
  fetchFromGitHub,
  SDL2,
  ffmpeg_6,
  fontconfig,
  git,
  lib,
  libGL,
  libxkbcommon,
  makeDesktopItem,
  copyDesktopItems,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
  wayland,
  wayland-scanner,
  nix-update-script,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gossip";
  version = "0.14.0";

  src = fetchFromGitHub {
    owner = "mikedilger";
    repo = "gossip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nv/NMLAka62u0WzvHMEW9XBVXpg9T8bNJiUegS/oj48=";
  };

  cargoHash = "sha256-rE7SErOhl2fcmvLairq+mvdnbDIk1aPo3eYqwRx5kkA=";

  postPatch = ''
    substituteInPlace $cargoDepsCopy/*/sdl2-sys-0.37.0/SDL/CMakeLists.txt \
      --replace-fail "cmake_minimum_required(VERSION 3.0.0)" "cmake_minimum_required(VERSION 3.0.0...3.5)" \
      --replace-fail "cmake_minimum_required(VERSION 3.4)" "cmake_minimum_required(VERSION 3.4...3.5)"
  '';

  # See https://github.com/mikedilger/gossip/blob/0.9/README.md.
  env.RUSTFLAGS = "--cfg tokio_unstable";

  # Vendored SDL2 uses `bool` / `false` as identifiers, rejected by gcc 15's C23 default.
  env.NIX_CFLAGS_COMPILE = "-std=gnu17";

  # Some users might want to add "rustls-tls(-native)" for Rust TLS instead of OpenSSL.
  buildFeatures = [
    "video-ffmpeg"
    "lang-cjk"
  ];

  nativeBuildInputs = [
    cmake
    git
    pkg-config
    rustPlatform.bindgenHook
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland-scanner
  ];

  buildInputs = [
    SDL2
    ffmpeg_6
    fontconfig
    libGL
    libxkbcommon
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland
    libx11
    libxcb
    libxcursor
    libxi
    libxrandr
  ];

  # Tests rely on local files, so disable them. (I'm too lazy to patch it.)
  doCheck = false;

  postInstall = ''
    mkdir -p $out/logo
    cp $src/logo/gossip.png $out/logo/gossip.png
    mkdir -p $out/share/icons/hicolor/128x128/apps
    ln -s $out/logo/gossip.png $out/share/icons/hicolor/128x128/apps/gossip.png
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    install -Dm644 packaging/flatpak/com.mikedilger.gossip.metainfo.xml -t $out/share/metainfo
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    install -Dm644 packaging/flatpak/com.mikedilger.gossip.metainfo.xml -t $out/share/metainfo
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  postFixup = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    # We don't want the bundled libraries.
    rm -rf $out/lib

    patchelf $out/bin/gossip \
      --add-rpath ${
        lib.makeLibraryPath [
          SDL2
          libGL
          libxkbcommon
          wayland
        ]
      }
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "Gossip";
      exec = "gossip";
      icon = "gossip";
      comment = finalAttrs.meta.description;
      desktopName = "Gossip";
      categories = [
        "Chat"
        "Network"
        "InstantMessaging"
      ];
      startupWMClass = "gossip";
      mimeTypes = [ "x-scheme-handler/nostr" ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    # last successful hydra build on darwin was in 2025
    broken = stdenv.hostPlatform.isDarwin;
    description = "Desktop client for nostr, an open social media protocol";
    downloadPage = "https://github.com/mikedilger/gossip/releases/tag/${finalAttrs.version}";
    homepage = "https://github.com/mikedilger/gossip";
    license = lib.licenses.mit;
    mainProgram = "gossip";
    maintainers = with lib.maintainers; [ msanft ];
    platforms = lib.platforms.unix;
  };
})
