{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  SDL2,
  libGLU,
  libGL,
  openal,
  lua5_1,
  luajit,
  freetype,
  physfs,
  libmodplug,
  mpg123,
  libvorbis,
  libogg,
  libtheora,
  which,
  autoconf,
  automake,
  libtool,
  libx11,
  withLuajit ? lib.meta.availableOn stdenv.hostPlatform luajit,
}:

stdenv.mkDerivation rec {
  pname = "love";
  version = "0.10.2";

  src = fetchFromGitHub {
    owner = "love2d";
    repo = "love";
    rev = version;
    sha256 = "19yfmlcx6w8yi4ndm5lni8lrsvnn77bxw5py0dc293nzzlaqa9ym";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    autoconf
    automake
    libtool
    which
    SDL2 # AM_PATH_SDL2
  ];
  buildInputs = [
    SDL2
    libx11 # SDl2 optional depend, for SDL_syswm.h
    libGLU
    libGL
    openal
    (if withLuajit then luajit else lua5_1)
    freetype
    physfs
    libmodplug
    mpg123
    libvorbis
    libogg
    libtheora
  ];

  preConfigure = "$shell ./platform/unix/automagic";

  configureFlags = [
    (lib.strings.withFeatureAs true "lua" (if withLuajit then "luajit" else "lua"))
  ];

  enableParallelBuilding = true;

  env.NIX_CFLAGS_COMPILE = lib.optionalString withLuajit "-DluaL_reg=luaL_Reg"; # needed since luajit-2.1.0-beta3

  meta = {
    homepage = "https://love2d.org";
    description = "Lua-based 2D game engine/scripting language";
    mainProgram = "love";
    license = lib.licenses.zlib;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.raskin ];
  };
}
