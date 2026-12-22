{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "snes9x2002";
  version = "0-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "snes9x2002";
    rev = "42779d0fae5da7cb66a5fef21f504a079078d91a";
    hash = "sha256-BRkuF3C4FyXJKNVi4Gpag+lSBaeTADoMu5ZGLsB/68Y=";
  };

  makefile = "Makefile";

  meta = {
    description = "Optimized port/rewrite of SNES9x 1.39 to Libretro";
    homepage = "https://github.com/libretro/snes9x2002";
    license = lib.licenses.unfreeRedistributable;
  };
}
