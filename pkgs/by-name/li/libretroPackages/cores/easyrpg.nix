{
  lib,
  cmake,
  easyrpg-player,
  fluidsynth,
  fmt,
  freetype,
  harfbuzz,
  lhasa,
  liblcf,
  libpng,
  libsndfile,
  libvorbis,
  libxmp,
  mkLibretroCore,
  mpg123,
  nlohmann_json,
  opusfile,
  pixman,
  pkg-config,
  speexdsp,
  wildmidi,
}:
mkLibretroCore {
  core = "easyrpg";
  inherit (easyrpg-player) version src;

  extraNativeBuildInputs = [
    cmake
    pkg-config
  ];

  extraBuildInputs = [
    fluidsynth
    fmt
    freetype
    harfbuzz
    lhasa
    liblcf
    libpng
    libsndfile
    libvorbis
    libxmp
    mpg123
    nlohmann_json
    opusfile
    pixman
    speexdsp
    wildmidi
  ];

  cmakeFlags = [ (lib.cmakeFeature "PLAYER_TARGET_PLATFORM" "libretro") ];
  makefile = "Makefile";

  # updated with easyrpg-player
  passthru.updateScript = null;

  meta = {
    description = "EasyRPG Player libretro port";
    homepage = "https://github.com/EasyRPG/Player";
    license = lib.licenses.gpl3Plus;
  };
}
