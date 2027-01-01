{
  lib,
  fetchFromGitHub,
  libGL,
  libx11,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "openlara";
  version = "0-unstable-2026-06-24";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "OpenLara";
    rev = "e4ce52edec5a9a6ad22b69d08c687bf070e68876";
    hash = "sha256-rCzRNUhN3kvwfWO4tYcVsKXKeVYHyo68Jc7aXBy6yb8=";
  };

  patches = [
    # https://github.com/libretro/OpenLara/pull/48
    ./openlara-fix-macos.patch
  ];

  extraBuildInputs = [
    libGL
    libx11
  ];

  makefile = "Makefile";
  preBuild = "cd src/platform/libretro";

  meta = {
    description = "Port of OpenLara, a classic Tomb Raider engine, to libretro";
    homepage = "https://github.com/libretro/OpenLara";
    license = with lib.licenses; [
      bsd2
      lgpl21Plus # minimp3
    ];
  };
}
