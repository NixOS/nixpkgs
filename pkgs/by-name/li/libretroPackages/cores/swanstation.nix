{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "swanstation";
  version = "0-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "swanstation";
    rev = "c79458aa0b1ec2b19705e4d1f2a9971db9b2590e";
    hash = "sha256-/CB9/PHXuEaL/8iEXCXuU9zaxIq8UnErIts1YF6vNDc=";
  };

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  cmakeFlags = [
    "-DBUILD_LIBRETRO_CORE=ON"
  ];

  meta = {
    description = "Port of SwanStation (a fork of DuckStation) to libretro";
    homepage = "https://github.com/libretro/swanstation";
    license = lib.licenses.gpl3Only;
  };
}
