{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "oberon";
  version = "0-unstable-2026-08-23";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "oberon-risc-emu";
    rev = "5be71d885b87b7cd7c635bf330764fcc4f3905fe";
    hash = "sha256-CBV1q8hlO/3QKHiNw8LnjcmjyKcIuFRAweY6+kvnfQ0=";
  };

  meta = {
    description = "Port of oberon-risc-emu to libretro";
    homepage = "https://github.com/libretro/oberon-risc-emu";
    license = lib.licenses.isc;
  };
}
