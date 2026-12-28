{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "nestopia";
  version = "0-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "nestopia";
    rev = "d071ee07c39b5501bb7de5122beae05e11649fc6";
    hash = "sha256-BouH1W1xthYsVZunM+D9ME5U1p6nrAs6GqamG1I0x7o=";
  };

  makefile = "Makefile";
  preBuild = "cd libretro";

  meta = {
    description = "Nestopia libretro port";
    homepage = "https://github.com/libretro/nestopia";
    license = lib.licenses.gpl2Only;
  };
}
