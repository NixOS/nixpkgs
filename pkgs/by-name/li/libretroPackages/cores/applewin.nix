{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
  xxd,
}:
mkLibretroCore {
  core = "applewin";
  version = "0-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "audetto";
    repo = "AppleWin";
    rev = "70cad20b2f603785f7871cf5dc14559a68097f36";
    fetchSubmodules = true;
    hash = "sha256-GnROJN/Ha8snESQSXKBFVr+jIxoqe0+YDrK4+4oH5Q0=";
  };

  extraNativeBuildInputs = [
    cmake
    xxd
  ];
  makefile = "Makefile";
  makeFlags = [ "applewin_libretro" ];
  cmakeFlags = [
    (lib.cmakeBool "BUILD_LIBRETRO" true)
    # The core has no option for a network card
    (lib.cmakeBool "ENABLE_NETWORKING" false)
  ];
  postBuild = "cd source/frontends/libretro";

  meta = {
    description = "Port of AppleWin to libretro";
    homepage = "https://github.com/audetto/AppleWin";
    license = lib.licenses.gpl2Plus;
  };
}
