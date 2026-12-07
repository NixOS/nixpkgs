{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  cmake,
}:
mkLibretroCore {
  core = "mgba";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mgba";
    rev = "1cf9aba08f86ce07e855cb255bfc254c56e24cd8";
    hash = "sha256-AOzEKC47/ogD1s+brPIKTDwL4ZxXRHJxK0unrjGbSB0=";
  };

  extraNativeBuildInputs = [ cmake ];
  cmakeFlags = [
    (lib.cmakeBool "LIBMGBA_ONLY" true)
    (lib.cmakeBool "BUILD_LIBRETRO" true)
  ];
  makefile = "Makefile";

  meta = {
    description = "Port of mGBA to libretro";
    homepage = "https://github.com/libretro/mgba";
    license = lib.licenses.mpl20;
  };
}
