{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  python3,
}:
mkLibretroCore {
  core = "blastem";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "blastem";
    rev = "1935a96634f89ff43ee43bcdbeb1d7257c70afdb";
    hash = "sha256-gqqWFVLxDf8u9LwPDdGvQdlCYvINeEAFezokkw8r55Q=";
  };

  # cpu_dsl.py generates the CPU cores at build time
  extraNativeBuildInputs = [ python3 ];

  meta = {
    description = "Port of BlastEm to libretro";
    homepage = "https://github.com/libretro/blastem";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
