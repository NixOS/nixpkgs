{
  lib,
  stdenv,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "opera";
  version = "0-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "opera-libretro";
    rev = "ad9d717a44076282f059830ddf52f716bbd844d2";
    hash = "sha256-GKrBszu+rJaeiciPrmOHZnRsnf0dG2K3/2o5kCfi47w=";
  };

  makefile = "Makefile";
  makeFlags = [ "CC_PREFIX=${stdenv.cc.targetPrefix}" ];

  meta = {
    description = "Opera is a port of 4DO/libfreedo to libretro";
    homepage = "https://github.com/libretro/libretro-o2em";
    license = lib.licenses.unfreeRedistributable;
  };
}
