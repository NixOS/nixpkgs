{
  lib,
  fetchFromGitHub,
  gitUpdater,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "virtualjaguar";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.13.1";
=======
<<<<<<< HEAD
  version = "3.13.1";
=======
  version = "3.15.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.15.0";
=======
  version = "3.13.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "virtualjaguar-libretro";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-dF+uUy32ycieE+scQXfCMNzLqhW1Sad+4myR031J+rY=";
=======
<<<<<<< HEAD
    hash = "sha256-dF+uUy32ycieE+scQXfCMNzLqhW1Sad+4myR031J+rY=";
=======
    hash = "sha256-750pqv93fecurroiq/k5gVDzUowifnYSugDV2SXhSH4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-750pqv93fecurroiq/k5gVDzUowifnYSugDV2SXhSH4=";
=======
    hash = "sha256-dF+uUy32ycieE+scQXfCMNzLqhW1Sad+4myR031J+rY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    patchShebangs scripts
  '';

  makefile = "Makefile";

  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    description = "Port of VirtualJaguar to libretro";
    homepage = "https://github.com/libretro/virtualjaguar-libretro";
    changelog = "https://github.com/libretro/virtualjaguar-libretro/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
  };
})
