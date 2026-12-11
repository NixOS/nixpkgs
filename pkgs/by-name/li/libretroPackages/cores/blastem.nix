{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  python3,
}:
mkLibretroCore {
  core = "blastem";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-25";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-25";
=======
  version = "0-unstable-2026-12-09";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-09";
=======
  version = "0-unstable-2026-11-25";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "blastem";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "1935a96634f89ff43ee43bcdbeb1d7257c70afdb";
    hash = "sha256-gqqWFVLxDf8u9LwPDdGvQdlCYvINeEAFezokkw8r55Q=";
=======
<<<<<<< HEAD
    rev = "1935a96634f89ff43ee43bcdbeb1d7257c70afdb";
    hash = "sha256-gqqWFVLxDf8u9LwPDdGvQdlCYvINeEAFezokkw8r55Q=";
=======
    rev = "b910633a2564a167939891c1c66b8b8de0c6f22f";
    hash = "sha256-jC+T7MY3TTP/g192yiGmKnWLNuWA3oqajK27dngHliw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "b910633a2564a167939891c1c66b8b8de0c6f22f";
    hash = "sha256-jC+T7MY3TTP/g192yiGmKnWLNuWA3oqajK27dngHliw=";
=======
    rev = "1935a96634f89ff43ee43bcdbeb1d7257c70afdb";
    hash = "sha256-gqqWFVLxDf8u9LwPDdGvQdlCYvINeEAFezokkw8r55Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # cpu_dsl.py generates the CPU cores at build time
  extraNativeBuildInputs = [ python3 ];

  meta = {
    description = "Port of BlastEm to libretro";
    homepage = "https://github.com/libretro/blastem";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
