{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "nestopia";
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "nestopia";
    rev = "f7f5868259ded630f4d6a6cb5837d11425b37864";
    hash = "sha256-QClpsOUxKG4tPOacjEAxFWfOblQKfPEyv/ydWtYA7ws=";
  };

  makefile = "Makefile";
  preBuild = "cd libretro";

  meta = {
    description = "Nestopia libretro port";
    homepage = "https://github.com/libretro/nestopia";
    license = lib.licenses.gpl2Only;
  };
}
