{
  lib,
  stdenv,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "opera";
  version = "0-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "opera-libretro";
    rev = "973f5dd1b9a85b9631c837c3de91bfac976487c7";
    hash = "sha256-MiV487u0oXiRr3v3dLa4ao9INHVj2z0eng2i3dkZKN8=";
  };

  makefile = "Makefile";
  makeFlags = [ "CC_PREFIX=${stdenv.cc.targetPrefix}" ];

  meta = {
    description = "Opera is a port of 4DO/libfreedo to libretro";
    homepage = "https://github.com/libretro/libretro-o2em";
    license = lib.licenses.unfreeRedistributable;
  };
}
