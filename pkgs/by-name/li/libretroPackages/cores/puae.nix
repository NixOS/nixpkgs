{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "puae";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-uae";
    rev = "f239f06419b39829881cd3b4d4511ea4a54df4a3";
    hash = "sha256-+hEo6B42Bdvx4+IPHdDXJanMMevdzkc9b/7m1J8wIVA=";
  };

  makefile = "Makefile";

  meta = {
    description = "Amiga emulator based on WinUAE";
    homepage = "https://github.com/libretro/libretro-uae";
    license = lib.licenses.gpl2Only;
  };
}
