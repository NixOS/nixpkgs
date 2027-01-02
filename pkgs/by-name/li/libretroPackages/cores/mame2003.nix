{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "mame2003";
  version = "0-unstable-2026-11-22";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mame2003-libretro";
    rev = "6db8b53904ec210b09f998b9e2299d650c6d7614";
    hash = "sha256-XQZOIhvt8EMO9KUNeOl2mct3FAbOPLp3jBd7TlcjeHY=";
  };

  env.NIX_CFLAGS_COMPILE = toString [
    # Fix build with GCC 14
    "-Wno-error=incompatible-pointer-types"
    # The bundled zlib defines fdopen to NULL on darwin
    "-Dfdopen=fdopen"
  ];

  makefile = "Makefile";

  meta = {
    description = "Port of MAME ~2003 to libretro, compatible with MAME 0.78 sets";
    homepage = "https://github.com/libretro/mame2003-libretro";
    # MAME license, non-commercial clause
    license = lib.licenses.unfreeRedistributable;
  };
}
