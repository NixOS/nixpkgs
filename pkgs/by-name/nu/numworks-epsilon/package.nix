{
  stdenv,
  lib,
  fetchFromGitHub,
  libpng,
  libjpeg,
  freetype,
  libxext,
  python3,
  imagemagick,
  pkg-config,
  python3Packages,
  makeDesktopItem,
  copyDesktopItems,
}:

stdenv.mkDerivation {
  pname = "numworks-epsilon";
  version = "26.1.0";

  src = fetchFromGitHub {
    owner = "numworks";
    repo = "epsilon";
    rev = "c2c8d18d1c656ae2b8c058a0ff75dd61c1c201cf";
    hash = "sha256-bJZi1GG31mfd0NUp+ERth/gAi/qSCNrTU7xsXdufUKA=";
  };

  nativeBuildInputs = [
    pkg-config
    copyDesktopItems
    python3
    python3Packages.lz4
    freetype
    imagemagick
  ];

  buildInputs = [
    libpng
    libjpeg
    libxext
  ];

  makeFlags = [
    "PLATFORM=simulator"
    "epsilon.bin"
  ];

  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp ./epsilon/output/release/linux/epsilon.bin $out/bin/epsilon

    # Build the logo
    assets="$src/shared/ion/src/simulator/assets"
    logo_dir="$out/share/icons/hicolor/scalable/apps"
    logo="$logo_dir/numworks.svg"
    mkdir -p "$logo_dir"

    # Take opening svg tag
    grep '<svg' "$assets/logo.svg" > "$logo"

    # Insert path from logo mask and change color
    grep path "$assets/icon_mask.svg" | sed 's/fill="[^"]*"/fill="#ffb734"/' >> "$logo"

    # Add remainder of logo
    grep -v '<svg' "$assets/logo.svg" >> "$logo"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "epsilon";
      exec = "epsilon";
      icon = "numworks";
      desktopName = "NumWorks Epsilon Calculator";
      categories = [
        "Utility"
        "Math"
      ];
      type = "Application";
    })
  ];

  meta = {
    description = "Simulator for Epsilon, a High-performance graphing calculator operating system";
    homepage = "https://numworks.com/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      erikbackman
      nyan
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "epsilon";
  };
}
