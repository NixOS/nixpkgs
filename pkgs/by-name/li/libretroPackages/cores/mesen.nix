{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "mesen";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mesen";
    rev = "db07fcfce64cb09e95b4c61bff39d94c457eeddb";
    hash = "sha256-/U6wqjC/CfMGXICieMd0pIK3Moi4wLZwcDC0tqr3ayw=";
  };

  makefile = "Makefile";
  preBuild = "cd Libretro";

  meta = {
    description = "Port of Mesen to libretro";
    homepage = "https://github.com/libretro/mesen";
    license = lib.licenses.gpl3Only;
  };
}
