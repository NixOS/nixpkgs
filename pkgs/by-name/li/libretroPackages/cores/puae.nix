{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "puae";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-uae";
    rev = "cf9ae8b26fdb9a8c81f49cb4cc2345df9e758c53";
    hash = "sha256-SGYfzg+j5FA1ypUazisotEB4o37kSDck1no80JzDetU=";
  };

  makefile = "Makefile";

  meta = {
    description = "Amiga emulator based on WinUAE";
    homepage = "https://github.com/libretro/libretro-uae";
    license = lib.licenses.gpl2Only;
  };
}
