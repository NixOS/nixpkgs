{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "picodrive";
  version = "0-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "picodrive";
    rev = "dbdec263599e9aed2a845899ee7e2c32ee74ef0c";
    hash = "sha256-YbNkayHcVShroSgTb/iU0iwNf2TYCIjZ1giWmUIhlSY=";
    fetchSubmodules = true;
  };

  dontConfigure = true;

  meta = {
    description = "Fast MegaDrive/MegaCD/32X emulator";
    homepage = "https://github.com/libretro/picodrive";
    license = lib.licenses.unfreeRedistributable;
  };
}
