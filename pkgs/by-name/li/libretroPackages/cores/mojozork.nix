{
  lib,
  fetchFromGitHub,
  cmake,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "mojozork";
  version = "0-unstable-2026-09-14";

  src = fetchFromGitHub {
    owner = "icculus";
    repo = "mojozork";
    rev = "ff7e00742a00acec8e175ddefb97520fb270df2d";
    hash = "sha256-AEqQMPjmqSdcbrsX6MvyOIhqUc64692wi6IO3C5jifw=";
  };

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  cmakeFlags = [ (lib.cmakeBool "LIBRETRO" true) ];

  meta = {
    description = "Infocom Z-Machine emulator core for libretro";
    homepage = "https://github.com/icculus/mojozork";
    license = lib.licenses.zlib;
  };
}
