{
  lib,
  stdenv,
  fetchurl,
  cmake,
  kdePackages,
  exiv2,
  graphicsmagick,
  libarchive,
  libraw,
  mpv,
  openslide,
  pugixml,
  qt6,
  qt6Packages,
  zxing-cpp,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "photoqt";
  version = "5.5";

  src = fetchurl {
    url = "https://photoqt.org/downloads/source/photoqt-${finalAttrs.version}.tar.gz";
    hash = "sha256-rbwu7T8GjfsiWSndCrV335XtNKz9ZbkQ+VHREf1HG98=";
  };

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
    qt6.qttools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    exiv2
    graphicsmagick
    libarchive
    libraw
    openslide
    pugixml
    qt6.qtbase
    qt6.qtcharts
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtlocation
    qt6.qtmultimedia
    qt6.qtpositioning
    qt6.qtsvg
    qt6Packages.poppler
    zxing-cpp
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    mpv
    qt6.qtwayland
  ];

  cmakeFlags = [
    (lib.cmakeBool "DEVIL" false)
    (lib.cmakeBool "CHROMECAST" false)
    (lib.cmakeBool "FREEIMAGE" false)
    (lib.cmakeBool "IMAGEMAGICK" false)
    (lib.cmakeBool "VIDEO_MPV" (!stdenv.hostPlatform.isDarwin))
  ];

  env.MAGICK_LOCATION = "${graphicsmagick}/include/GraphicsMagick";

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    mv $out/bin/photoqt.app $out/Applications
    makeWrapper $out/{Applications/photoqt.app/Contents/MacOS,bin}/photoqt
  '';

  meta = {
    description = "Simple, yet powerful and good looking image viewer";
    homepage = "https://photoqt.org/";
    license = lib.licenses.gpl2Plus;
    mainProgram = "photoqt";
    maintainers = with lib.maintainers; [ wegank ];
    platforms = lib.platforms.unix;
    # cplusplus/singletons/scripts/pqc_scriptsimages.cpp:1740:19: error: no matching function for call to 'setxattr'
    badPlatforms = lib.platforms.darwin;
  };
})
