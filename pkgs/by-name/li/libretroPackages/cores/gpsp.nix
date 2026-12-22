{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "gpsp";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "gpsp";
    rev = "6d362f608b1ea758062c8a0720f921946229ecf6";
    hash = "sha256-BdnhnnezmosL8wAwxHQ+7S946z0401oM9phxaIWPe08=";
  };

  makefile = "Makefile";

  meta = {
    description = "Port of gpSP to libretro";
    homepage = "https://github.com/libretro/gpsp";
    license = lib.licenses.gpl2Only;
  };
}
