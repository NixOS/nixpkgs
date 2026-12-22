{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "cap32";
  version = "0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-cap32";
    rev = "53ad3c3757fb8a7db1e77188248414be21ae20a0";
    hash = "sha256-FkYQ1QkeArYE6vkNQd5CO9a4pBEPMYBmg8dE/wnl3OE=";
  };

  makefile = "Makefile";

  meta = {
    description = "Caprice32 libretro port (Amstrad CPC emulator)";
    homepage = "https://github.com/libretro/libretro-cap32";
    license = lib.licenses.gpl2Only;
  };
}
