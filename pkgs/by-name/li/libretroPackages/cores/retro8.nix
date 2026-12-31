{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "retro8";
  version = "0-unstable-2026-04-20";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "retro8";
    rev = "ddc06a142398ee9755894b3f0bb17c8dc428151d";
    hash = "sha256-AW6vxAinUhCSIygNEcXAfVYzPaxPdadJhoTD8DTQCDI=";
  };

  makefile = "Makefile";

  meta = {
    description = "Port of Retro8 to libretro";
    homepage = "https://github.com/libretro/retro8";
    license = lib.licenses.gpl3Only;
  };
}
