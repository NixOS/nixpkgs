{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "freeintv";
  version = "0-unstable-2026-11-28";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "freeintv";
    rev = "23fdc03330c31dc7c866ef216a74baf25e4095e5";
    hash = "sha256-k+u1ybQZtCjhsY3B2Rh3xVvge767QOUW9Xh+wZByr+E=";
  };

  makefile = "Makefile";

  meta = {
    description = "FreeIntv libretro port";
    homepage = "https://github.com/libretro/freeintv";
    license = lib.licenses.gpl3Only;
  };
}
