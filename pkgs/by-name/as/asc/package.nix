{
  fetchFromGitHub,
  lib,
  stdenv,
  SDL,
  SDL_image,
  SDL_mixer,
  SDL_sound,
  libsigcxx_2_0,
  physfs,
  boost,
  expat,
  freetype,
  libjpeg,
  wxwidgets_3_2,
  lua5_2_compat,
  perl,
  pkg-config,
  zlib,
  zip,
  bzip2,
  libpng,
  libtiff,
  fluidsynth,
  libmikmod,
  libvorbis,
  flac,
  libogg,
}:
let
  lua = lua5_2_compat;
in

stdenv.mkDerivation {
  pname = "asc";
  version = "2.6.3.0";

  src = fetchFromGitHub {
    owner = "ValHaris";
    repo = "asc-hq";
    rev = "fa3bca082a5cea2b35812349f99b877f0113aef0";
    hash = "sha256-atamYCN2mOqxV6auToTeWdpKuFfC+GLfLdRsfT0ouwQ=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    perl
    pkg-config
    zip
  ];

  buildInputs = [
    SDL
    SDL_image
    SDL_mixer
    SDL_sound
    physfs
    boost
    expat
    freetype
    libjpeg
    wxwidgets_3_2
    lua
    zlib
    bzip2
    libpng
    libtiff
    fluidsynth
    libmikmod
    flac
    libvorbis
    libogg
    libsigcxx_2_0
  ];

  configureFlags = [
    "--with-wx-config=${lib.getExe' (lib.getDev wxwidgets_3_2) "wx-config"}"
    "SDL_CONFIG=${lib.getExe' (lib.getDev SDL) "sdl-config"}"
    "ac_cv_path_freetype_config=${lib.getExe' (lib.getDev freetype) "freetype-config"}"
  ];

  meta = {
    description = "Turn based strategy game";

    longDescription = ''
      Advanced Strategic Command is a free, turn based strategy game. It is
      designed in the tradition of the Battle Isle series from Bluebyte and is
      currently available for Windows and Linux.
    '';

    homepage = "https://www.asc-hq.org/";

    license = lib.licenses.gpl2Plus;

    maintainers = with lib.maintainers; [ raskin ];
    platforms = lib.platforms.linux;
  };
}
