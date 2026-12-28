{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "gw";
  version = "0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "gw-libretro";
    rev = "864cffd1a73acfecc79c9e9daec9f45d71b44efd";
    hash = "sha256-TmY792OalSNaqkqU7SgYSUswa9s0OzZfF+CDPITzVoQ=";
  };

  makefile = "Makefile";

  meta = {
    description = "Port of Game and Watch to libretro";
    homepage = "https://github.com/libretro/gw-libretro";
    license = lib.licenses.zlib;
  };
}
