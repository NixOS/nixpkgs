{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  makeWrapper,
  alsa-lib,
  ffmpeg,
  fontconfig,
  freetype,
  libdrm,
  libGL,
  libx11,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
}:

let
  cargoFlags = [
    "--package"
    "frame-app"
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "frame-media-converter";
  version = "0.33.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "66HEX";
    repo = "frame";
    tag = finalAttrs.version;
    hash = "sha256-oUJ6yiSZGrpdKra22H/nyLjDh9f6p9gOA9TeXjlDuRY=";
  };

  cargoHash = "sha256-Rq2/CWxKN7HmmFtmt26CMfVwmwc4Wl2wnbvB9inVsHw=";
  cargoBuildFlags = cargoFlags;
  cargoTestFlags = cargoFlags;

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    libdrm
    libGL
    libx11
    libxcb
    libxkbcommon
    vulkan-loader
    wayland
  ];

  postInstall = ''
    install -Dm444 frame-app/resources/frame.desktop.in \
      $out/share/applications/frame.desktop
    substituteInPlace $out/share/applications/frame.desktop \
      --replace-fail '$APP_NAME' Frame \
      --replace-fail '$APP_CLI' frame \
      --replace-fail '$APP_ICON' frame

    for icon in \
      32:32x32.png \
      64:64x64.png \
      128:128x128.png \
      256:128x128@2x.png \
      512:icon.png
    do
      size="''${icon%%:*}"
      file="''${icon#*:}"
      install -Dm444 "frame-app/resources/app-icons/$file" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/frame.png"
    done
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======

    install -Dm644 packaging/flathub/io.github._66HEX.Frame.metainfo.xml -t $out/share/metainfo
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======

    install -Dm644 packaging/flathub/io.github._66HEX.Frame.metainfo.xml -t $out/share/metainfo
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  postFixup = ''
    patchelf $out/bin/frame --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    }

    wrapProgram $out/bin/frame \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      --set FRAME_USE_SYSTEM_MEDIA_TOOLS 1 \
      --set FRAME_UPDATE_EXPLANATION \
        'This Nixpkgs build is managed by Nix. Install updates through your Nix profile, flake, or NixOS configuration.'
  '';

  meta = {
    description = "Native desktop interface for FFmpeg media conversion";
    homepage = "https://github.com/66HEX/frame";
    changelog = "https://github.com/66HEX/frame/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    mainProgram = "frame";
    maintainers = [ lib.maintainers._66HEX ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
