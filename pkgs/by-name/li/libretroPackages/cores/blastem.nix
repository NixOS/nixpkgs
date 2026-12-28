{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  python3,
}:
mkLibretroCore {
  core = "blastem";
  version = "0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "blastem";
    rev = "b910633a2564a167939891c1c66b8b8de0c6f22f";
    hash = "sha256-jC+T7MY3TTP/g192yiGmKnWLNuWA3oqajK27dngHliw=";
  };

  # cpu_dsl.py generates the CPU cores at build time
  extraNativeBuildInputs = [ python3 ];

  meta = {
    description = "Port of BlastEm to libretro";
    homepage = "https://github.com/libretro/blastem";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
