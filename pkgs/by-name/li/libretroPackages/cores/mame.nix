{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  python3,
  alsa-lib,
  libGLU,
  libGL,
}:
mkLibretroCore {
  core = "mame";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
  version = "0-unstable-2026-12-11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-11";
=======
  version = "0-unstable-2026-12-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mame";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "cbcc82810e126c0fdb6fbae4ecef66bf71ff3dde";
    hash = "sha256-x2vD7Yga92CTy7i2ERfJchj4HQAWldApbCHZdzQ+4Lw=";
=======
<<<<<<< HEAD
    rev = "cbcc82810e126c0fdb6fbae4ecef66bf71ff3dde";
    hash = "sha256-x2vD7Yga92CTy7i2ERfJchj4HQAWldApbCHZdzQ+4Lw=";
=======
    rev = "b92ba3f8e9dbff96d7fcaa39b66e86ba99c0c938";
    hash = "sha256-xILPjKuOlvX84b7wXvQp5joLXg46BB9yR6wPyOniSDU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "b92ba3f8e9dbff96d7fcaa39b66e86ba99c0c938";
    hash = "sha256-xILPjKuOlvX84b7wXvQp5joLXg46BB9yR6wPyOniSDU=";
=======
    rev = "cbcc82810e126c0fdb6fbae4ecef66bf71ff3dde";
    hash = "sha256-x2vD7Yga92CTy7i2ERfJchj4HQAWldApbCHZdzQ+4Lw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [ python3 ];
  extraBuildInputs = [
    alsa-lib
    libGLU
    libGL
  ];
  # Setting this is breaking compilation of src/3rdparty/genie for some reason
  makeFlags = [ "ARCH=" ];

  meta = {
    description = "Port of MAME to libretro";
    homepage = "https://github.com/libretro/mame";
    license = with lib.licenses; [
      bsd3
      gpl2Plus
    ];
  };
}
