{
  lib,
  stdenv,
  fetchFromGitHub,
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
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "methane";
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
  };
})
