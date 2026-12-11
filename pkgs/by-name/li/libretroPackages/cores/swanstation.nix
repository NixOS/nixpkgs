{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "swanstation";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-10-24";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-10-24";
=======
  version = "0-unstable-2026-12-13";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-13";
=======
  version = "0-unstable-2026-10-24";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "swanstation";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "631f0fb31b809e0f889d7c551fe695788e39c1d3";
    hash = "sha256-m6ImnlrdWplX6aRektSve+vHkCJ1nY7bnqQPYSY0+c8=";
=======
<<<<<<< HEAD
    rev = "631f0fb31b809e0f889d7c551fe695788e39c1d3";
    hash = "sha256-m6ImnlrdWplX6aRektSve+vHkCJ1nY7bnqQPYSY0+c8=";
=======
    rev = "c79458aa0b1ec2b19705e4d1f2a9971db9b2590e";
    hash = "sha256-/CB9/PHXuEaL/8iEXCXuU9zaxIq8UnErIts1YF6vNDc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "c79458aa0b1ec2b19705e4d1f2a9971db9b2590e";
    hash = "sha256-/CB9/PHXuEaL/8iEXCXuU9zaxIq8UnErIts1YF6vNDc=";
=======
    rev = "631f0fb31b809e0f889d7c551fe695788e39c1d3";
    hash = "sha256-m6ImnlrdWplX6aRektSve+vHkCJ1nY7bnqQPYSY0+c8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
