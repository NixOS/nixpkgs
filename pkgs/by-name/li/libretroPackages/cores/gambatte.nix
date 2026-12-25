{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "gambatte";
  version = "0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "gambatte-libretro";
    rev = "c29be25df4e65241cb91830f138e2ef93a4cbdbd";
    hash = "sha256-Q6Gaj9KsAs2CKGozUOyvAx3JraN59lyEVnbmQzbBo3Q=";
  };

  meta = {
    description = "Gambatte libretro port";
    homepage = "https://github.com/libretro/gambatte-libretro";
    license = lib.licenses.gpl2Only;
  };
}
