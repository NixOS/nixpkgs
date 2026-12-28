{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "swanstation";
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "swanstation";
    rev = "523fd5c201880d8290c147841eaeeb5921ddb05c";
    hash = "sha256-gBMFukmKRArjAQRmxa8untjEohrELLueIyhyId9iJZo=";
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
