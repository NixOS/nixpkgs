{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "o2em";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-07-21";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-07-21";
=======
  version = "0-unstable-2026-12-13";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-13";
=======
  version = "0-unstable-2026-07-21";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-o2em";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "679d6fec04963f6e70a7ec217e3d0ebb1fe472fc";
    hash = "sha256-s09Enxt3ziiAITNWk6FVgOblE2T2t1UjyI2TFbl3LtQ=";
=======
<<<<<<< HEAD
    rev = "679d6fec04963f6e70a7ec217e3d0ebb1fe472fc";
    hash = "sha256-s09Enxt3ziiAITNWk6FVgOblE2T2t1UjyI2TFbl3LtQ=";
=======
    rev = "14629e951febf3ff15d3ecb47cc8b4d010e8f535";
    hash = "sha256-rAnKA55DVyfb5jsuctCCZdFVeCVBpka7O7Bt0Sln8DE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "14629e951febf3ff15d3ecb47cc8b4d010e8f535";
    hash = "sha256-rAnKA55DVyfb5jsuctCCZdFVeCVBpka7O7Bt0Sln8DE=";
=======
    rev = "679d6fec04963f6e70a7ec217e3d0ebb1fe472fc";
    hash = "sha256-s09Enxt3ziiAITNWk6FVgOblE2T2t1UjyI2TFbl3LtQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  makefile = "Makefile";

  meta = {
    description = "Port of O2EM to libretro";
    homepage = "https://github.com/libretro/libretro-o2em";
    license = lib.licenses.artistic1;
  };
}
