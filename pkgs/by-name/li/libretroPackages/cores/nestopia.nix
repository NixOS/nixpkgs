{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "nestopia";
  version = "0-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "nestopia";
    rev = "d613c2c38f6d30aea69394f62d26a45a8a0932dc";
    hash = "sha256-chquHS+0TLn057EprydY795GVWs8gE4tyZxMlDsl3Sc=";
  };

  makefile = "Makefile";
  preBuild = "cd libretro";

  meta = {
    description = "Nestopia libretro port";
    homepage = "https://github.com/libretro/nestopia";
    license = lib.licenses.gpl2Only;
  };
}
