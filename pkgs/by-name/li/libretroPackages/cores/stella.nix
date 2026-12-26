{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "stella";
  version = "0-unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "stella-emu";
    repo = "stella";
    rev = "64e84f89105bc86486ad4cab4039222b254e776d";
    hash = "sha256-CgWC+rcOLcgqJ1ru0PkYoawyf+8/sJfmTEqSrRAWbSE=";
  };

  makefile = "Makefile";
  preBuild = "cd src/os/libretro";
  dontConfigure = true;

  meta = {
    description = "Port of Stella to libretro";
    homepage = "https://github.com/stella-emu/stella";
    license = lib.licenses.gpl2Only;
  };
}
