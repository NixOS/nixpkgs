{
  lib,
  mkLibretroCore,
  asciidoctor,
  cmake,
  doxygen,
  easyrpg-player,
  pkg-config,
  flac,
  fluidsynth,
  fmt,
  freetype,
  glib,
  harfbuzz,
  lhasa,
  liblcf,
  libpng,
  libsndfile,
  libsysprof-capture,
  libvorbis,
  libxmp,
  mpg123,
  nlohmann_json,
  opusfile,
  pcre2,
  pixman,
  speexdsp,
  wildmidi,
}:
mkLibretroCore {
  core = "easyrpg";
  inherit (easyrpg-player) version src;

  extraNativeBuildInputs = [
    asciidoctor
    cmake
    doxygen
    pkg-config
  ];
  extraBuildInputs = [
    flac # needed by libsndfile
    fluidsynth
    fmt
    freetype
    glib
    harfbuzz
    lhasa
    liblcf
    libpng
    libsndfile
    libsysprof-capture # needed by glib
    libvorbis
    libxmp
    mpg123
    nlohmann_json
    opusfile
    pcre2 # needed by glib
    pixman
    speexdsp
    wildmidi
  ];
  cmakeFlags = [
    "-DBUILD_SHARED_LIBS=ON"
    "-DPLAYER_TARGET_PLATFORM=libretro"
    "-DCMAKE_INSTALL_DATADIR=${placeholder "out"}/share"
  ];
  makefile = "Makefile";

  # updated with easyrpg-player
  passthru.updateScript = null;

  meta = {
    description = "EasyRPG Player libretro port";
    homepage = "https://github.com/EasyRPG/Player";
    license = lib.licenses.gpl3Plus;
  };
}
