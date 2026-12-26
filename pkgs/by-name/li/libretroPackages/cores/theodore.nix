{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "theodore";
  version = "0-unstable-2026-12-18";

  src = fetchFromGitHub {
    owner = "Zlika";
    repo = "theodore";
    rev = "5d3cf97e91efd7c3ce0e297d187d65a4a7bac106";
    hash = "sha256-EA9MmHORk2HfuwxjjavF50i2CnJDuKFubeFkmhuA+6o=";
    fetchSubmodules = true;
  };

  makefile = "Makefile";

  meta = {
    description = "Thomson MO/TO emulator core for libretro";
    homepage = "https://github.com/Zlika/theodore";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kaistarkk ];
  };
}
