{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "freeintv";
  version = "0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "freeintv";
    rev = "73d7dc863e0cadc798c0cdf110901dd0a0ed8c36";
    hash = "sha256-ogWzrf+U6ZVc0nrUQkjq1Aa1DROH2u3Ib9iIKSgc+rs=";
  };

  makefile = "Makefile";

  meta = {
    description = "FreeIntv libretro port";
    homepage = "https://github.com/libretro/freeintv";
    license = lib.licenses.gpl3Only;
  };
}
