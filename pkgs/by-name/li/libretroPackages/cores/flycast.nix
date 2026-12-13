{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  cmake,
  libGL,
  libGLU,
}:
mkLibretroCore {
  core = "flycast";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "flyinghead";
    repo = "flycast";
    rev = "ecd369ff8dc5f41c450b88ef11bc0aed091bb064";
    hash = "sha256-V3BtZR10f8PET/hUB9F1Y30lEIoNY0/VmpBq6iGtUic=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [ cmake ];
  extraBuildInputs = [
    libGL
    libGLU
  ];
  cmakeFlags = [ "-DLIBRETRO=ON" ];
  makefile = "Makefile";

  meta = {
    description = "Flycast libretro port";
    homepage = "https://github.com/flyinghead/flycast";
    license = lib.licenses.gpl2Only;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
