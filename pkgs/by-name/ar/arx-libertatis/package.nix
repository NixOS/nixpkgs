{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  zlib,
  boost,
  openal,
  glm,
  freetype,
  libGLU,
  SDL2,
  libepoxy,
  dejavu_fonts,
  inkscape,
  optipng,
  imagemagick,
  withCrashReporter ? !stdenv.hostPlatform.isDarwin,
  qt5,
  curl ? null,
  gdb ? null,
}:

let
  inherit (lib)
    licenses
    maintainers
    optionals
    optionalString
    platforms
    ;
in

stdenv.mkDerivation (finalAttrs: {
  pname = "arx-libertatis";
  version = "1.2.1";

  src = fetchFromGitHub {
    owner = "arx";
    repo = "ArxLibertatis";
    rev = finalAttrs.version;
    sha256 = "GBJcsibolZP3oVOTSaiVqG2nMmvXonKTp5i/0NNODKY=";
  };

  nativeBuildInputs = [
    cmake
    inkscape
    imagemagick
    optipng
  ]
  ++ optionals withCrashReporter [ qt5.wrapQtAppsHook ];

  buildInputs = [
    zlib
    boost
    openal
    glm
    freetype
    libGLU
    SDL2
    libepoxy
  ]
  ++ optionals withCrashReporter [
    qt5.qtbase
    curl
  ]
  ++ optionals stdenv.hostPlatform.isLinux [ gdb ];

  cmakeFlags = [
    (lib.cmakeFeature "DATA_DIR_PREFIXES" "$out/share")
    (lib.cmakeFeature "ImageMagick_convert_EXECUTABLE" "${imagemagick.out}/bin/convert")
    (lib.cmakeFeature "ImageMagick_mogrify_EXECUTABLE" "${imagemagick.out}/bin/mogrify")
    (lib.cmakeBool "USE_LDGOLD" false)
  ];

  dontWrapQtApps = true;

  postInstall = ''
    ln -sf \
      ${dejavu_fonts}/share/fonts/truetype/DejaVuSansMono.ttf \
      $out/share/games/arx/misc/dejavusansmono.ttf
  ''
  + optionalString withCrashReporter ''
    wrapQtApp "$out/libexec/arxcrashreporter"
  '';

  meta = {
    description = "First-person role-playing game / dungeon crawler";
    longDescription = ''
      A cross-platform, open source port of Arx Fatalis, a 2002
      first-person role-playing game / dungeon crawler
      developed by Arkane Studios.
    '';
    homepage = "https://arx-libertatis.org/";
    license = licenses.gpl3Plus;
    maintainers = with maintainers; [ rnhmjoj ];
    platforms = platforms.linux;
  };

})
