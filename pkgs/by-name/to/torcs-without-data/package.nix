{
  fetchpatch,
  fetchurl,
  lib,
  stdenv,
  libGLU,
  libglut,
  libx11,
  plib,
  openal,
  freealut,
  libxrandr,
  xorgproto,
  libxext,
  libsm,
  libice,
  libxi,
  libxt,
  libxrender,
  libxxf86vm,
  libvorbis,
  libpng,
  sdl3,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "torcs-without-data";
  version = "1.3.11";

  src = fetchurl {
    url = "mirror://sourceforge/torcs/all-in-one/${finalAttrs.version}/torcs-${finalAttrs.version}.tar.bz2";
    sha256 = "sha256-sQTrJ4ux0S9rXraf8f5kmVnsNgib6dAnc5jZee2fx+g=";
  };

  patches = [
    (fetchpatch {
      url = "https://salsa.debian.org/games-team/torcs/raw/fb0711c171b38c4648dc7c048249ec20f79eb8e2/debian/patches/format-argument.patch";
      sha256 = "sha256-9tVBdVxk6YU4CXK633jYakq8BkDFx40bEjOBOhN/46g=";
      postFetch = ''
        sed -i 's/\r$//' "$out"
      '';
    })
  ];

  postPatch = ''
    sed -i -e s,/bin/bash,`type -P bash`, src/linux/torcs.in
  '';

  # GCC 16 defaults to C++20, which breaks autoconf's C++11 probe and causes
  # configure to force -std=gnu++11; TORCS 1.3.11 requires at least C++14
  # (aggregate initialization with default member initializers).
  env.CXXFLAGS = "-std=gnu++17";

  buildInputs = [
    libGLU
    libglut
    libx11
    plib
    openal
    freealut
    libxrandr
    xorgproto
    libxext
    libsm
    libice
    libxi
    libxt
    libxrender
    libxxf86vm
    libpng
    sdl3
    zlib
    libvorbis
  ];

  meta = {
    description = "Car racing game (does not come with the game data required to run)";
    homepage = "https://torcs.sourceforge.net/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ pixel-87 ];
    platforms = lib.platforms.linux;
  };
})
