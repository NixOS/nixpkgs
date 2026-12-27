{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "gambatte";
  version = "0-unstable-2026-12-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "gambatte-libretro";
    rev = "5ab5012179b54dd2f8c142f324d3e714c98cecac";
    hash = "sha256-vI9K6ZSNl3eQsRVW4wR0R3DcIO29TI4FpNrFPf9zYec=";
  };

  meta = {
    description = "Gambatte libretro port";
    homepage = "https://github.com/libretro/gambatte-libretro";
    license = lib.licenses.gpl2Only;
  };
}
