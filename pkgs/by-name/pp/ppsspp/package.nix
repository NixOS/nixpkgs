{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  copyDesktopItems,
  curl,
  fontconfig,
  fribidi,
  glew,
  libffi,
  libx11,
  libzip,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  pkg-config,
  python3,
  sdl3,
  sdl3-ttf,
  snappy,
  vulkan-loader,
  wayland,
  zlib,

  useSystemSnappy ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ppsspp";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "hrydgard";
    repo = "ppsspp";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-zX4kR2D/qOr5VlIUFkCU7YgpLBu4TOiSktLWB6YbApY=";
  };

  nativeBuildInputs = [
    cmake
    copyDesktopItems
    makeWrapper
    pkg-config
    python3
  ];

  buildInputs = [
    curl
    fontconfig
    fribidi
    glew
    libffi
    libx11
    libzip
    sdl3
    sdl3-ttf
    vulkan-loader
    wayland
    zlib
  ]
  ++ lib.optionals useSystemSnappy [
    snappy
  ];

  cmakeFlags = [
    (lib.cmakeBool "HEADLESS" true)
    (lib.cmakeBool "USE_SYSTEM_LIBZIP" true)
    (lib.cmakeBool "USE_SYSTEM_SNAPPY" useSystemSnappy)
    (lib.cmakeFeature "OpenGL_GL_PREFERENCE" "GLVND")
  ];

  desktopItems = [
    (makeDesktopItem {
      desktopName = "PPSSPP";
      name = "ppsspp";
      exec = "ppsspp";
      icon = "ppsspp";
      comment = "Play PSP games on your computer";
      categories = [
        "Game"
        "Emulator"
      ];
    })
  ];

  postPatch = ''
    substituteInPlace git-version.cmake --replace-fail unknown ${finalAttrs.src.tag}
    substituteInPlace UI/NativeApp.cpp --replace-fail /usr/share $out/share
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/{applications,ppsspp/bin,icons}
    install -Dm555 PPSSPPHeadless $out/share/ppsspp/bin/
    makeWrapper $out/share/ppsspp/bin/PPSSPPHeadless $out/bin/ppsspp-headless
    install -Dm555 PPSSPPSDL $out/share/ppsspp/bin/
    mv assets $out/share/ppsspp
    mv ../icons/hicolor $out/share/icons
    makeWrapper $out/share/ppsspp/bin/PPSSPPSDL $out/bin/ppsspp --prefix LD_LIBRARY_PATH : ${
      lib.makeLibraryPath [
        curl
        vulkan-loader
      ]
    };

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://www.ppsspp.org/";
    changelog = "https://www.ppsspp.org/news/release-${finalAttrs.version}/";
    description = "HLE Playstation Portable emulator, written in C++";
    longDescription = ''
      PPSSPP is a PSP emulator, which means that it can run games and other
      software that was originally made for the Sony PSP.

      The PSP had multiple types of software. The two most common are native PSP
      games on UMD discs and downloadable games (that were stored in the
      directory PSP/GAME on the "memory stick"). But there were also UMD Video
      discs, and PS1 games that could run in a proprietary emulator. PPSSPP does
      not run those.
    '';
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ Gliczy ];
    mainProgram = "ppsspp";
    platforms = lib.platforms.linux;
  };
})
