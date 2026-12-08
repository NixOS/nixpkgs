{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  type ? "x64",
}:
mkLibretroCore {
  core = "vice-${type}";
  version = "0-unstable-2026-11-28";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "vice-libretro";
    rev = "9dba3735d988a857a596cabcc0281ad20bcc90e4";
    hash = "sha256-1VHDhLErBtWrJ7epCw9ZjKQLSr/AWExGV5NVn7zelAU=";
  };

  makefile = "Makefile";

  env = {
    EMUTYPE = "${type}";
  };

  meta = {
    description = "Port of vice to libretro";
    homepage = "https://github.com/libretro/vice-libretro";
    license = lib.licenses.gpl2;
  };
}
