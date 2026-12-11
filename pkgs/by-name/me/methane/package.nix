{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pkg-config,
  SDL2,
  SDL2_image,
  SDL2_mixer,
  fontconfig,
  freealut,
  libglut,
  gettext,
  libGL,
  libGLU,
  openal,
  quesoglc,
  clanlib,
  libxrender,
  libmikmod,
  alsa-lib,
  nix-update-script,
  libxinerama,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  alsa-lib,
  cmake,
  copyDesktopItems,
  libx11,
  libxinerama,
  libxrender,
  makeDesktopItem,
  vulkan-headers,
  vulkan-loader,
  nix-update-script,
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  pkg-config,
  SDL2,
  SDL2_image,
  SDL2_mixer,
  fontconfig,
  freealut,
  libglut,
  gettext,
  libGL,
  libGLU,
  openal,
  quesoglc,
  clanlib,
  libxrender,
  libmikmod,
  alsa-lib,
  nix-update-script,
  libxinerama,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "methane";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "2.1.0";

  src = fetchFromGitHub {
    repo = "methane";
    owner = "rombust";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rByJqkhYsRuv0gTug+vP2qgkRY8TnX+Qx4/MbAmPTOU=";
  };

  nativeBuildInputs = [
    gettext
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_image
    SDL2_mixer
    fontconfig
    freealut
    libglut
    libGL
    libGLU
    openal
    quesoglc
    clanlib
    libxrender
    libxinerama
    libmikmod
    alsa-lib
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin/ $out/share/methane/ $out/share/docs/
    cp methane $out/bin
    cp -r resources/* $out/share/methane/.
    cp -r docs/* $out/share/docs/.
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/rombust/methane";
    description = "Clone of Taito's Bubble Bobble arcade game released for Amiga in 1993 by Apache Software";
    mainProgram = "methane";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "3.0.3";

  src = fetchFromGitHub {
    owner = "rombust";
    repo = "methane";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1xD8ELUx0qowch9Q4gVP+6HAY8u0SA3io9g6FwPIx/s=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    copyDesktopItems
  ];

  buildInputs = [
    alsa-lib
    libx11
    libxinerama
    libxrender
    vulkan-headers
    vulkan-loader
  ];

  # Upstream has no install target
  installPhase = ''
    runHook preInstall

    install -Dm755 methane -t $out/bin
    mkdir -p $out/share/methane
    cp -r ../resources/. $out/share/methane

    for size in 24 48 128 256; do
      install -Dm644 ../icons/icon''${size}x$size.png \
        $out/share/icons/hicolor/''${size}x$size/apps/methane.png
    done

    runHook postInstall
  '';

  # Loaded with dlopen
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} $out/bin/methane
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "methane";
      exec = "methane";
      icon = "methane";
      desktopName = "Super Methane Brothers";
      comment = finalAttrs.meta.description;
      categories = [
        "Game"
        "ArcadeGame"
      ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Clone of Taito's Bubble Bobble arcade game released for Amiga in 1993 by Apache Software";
    homepage = "https://github.com/rombust/methane";
    changelog = "https://github.com/rombust/methane/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "methane";
    platforms = lib.platforms.linux;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "2.1.0";

  src = fetchFromGitHub {
    repo = "methane";
    owner = "rombust";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rByJqkhYsRuv0gTug+vP2qgkRY8TnX+Qx4/MbAmPTOU=";
  };

  nativeBuildInputs = [
    gettext
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_image
    SDL2_mixer
    fontconfig
    freealut
    libglut
    libGL
    libGLU
    openal
    quesoglc
    clanlib
    libxrender
    libxinerama
    libmikmod
    alsa-lib
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin/ $out/share/methane/ $out/share/docs/
    cp methane $out/bin
    cp -r resources/* $out/share/methane/.
    cp -r docs/* $out/share/docs/.
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/rombust/methane";
    description = "Clone of Taito's Bubble Bobble arcade game released for Amiga in 1993 by Apache Software";
    mainProgram = "methane";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
