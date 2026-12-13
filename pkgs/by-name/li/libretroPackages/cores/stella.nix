{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "stella";
  version = "0-unstable-2026-12-08";

  src = fetchFromGitHub {
    owner = "stella-emu";
    repo = "stella";
    rev = "e56fc97f2cfa285186e8e5bf8c3a1c849f43a026";
    hash = "sha256-7H07/gd+EAyZZcrIjLeRXBLSk/T/1Owttz/z6Cuym9o=";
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
