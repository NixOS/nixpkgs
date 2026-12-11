{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "puae";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-09";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-09";
=======
  version = "0-unstable-2026-12-02";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-02";
=======
  version = "0-unstable-2026-11-09";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-uae";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "d366f77c60e5a5f059f129cc3773d3048306083b";
    hash = "sha256-jK39P8l927rEdSsLoYmKjhCRvUBXdj0vGKgWTW8xbCc=";
=======
<<<<<<< HEAD
    rev = "d366f77c60e5a5f059f129cc3773d3048306083b";
    hash = "sha256-jK39P8l927rEdSsLoYmKjhCRvUBXdj0vGKgWTW8xbCc=";
=======
    rev = "f239f06419b39829881cd3b4d4511ea4a54df4a3";
    hash = "sha256-+hEo6B42Bdvx4+IPHdDXJanMMevdzkc9b/7m1J8wIVA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "f239f06419b39829881cd3b4d4511ea4a54df4a3";
    hash = "sha256-+hEo6B42Bdvx4+IPHdDXJanMMevdzkc9b/7m1J8wIVA=";
=======
    rev = "d366f77c60e5a5f059f129cc3773d3048306083b";
    hash = "sha256-jK39P8l927rEdSsLoYmKjhCRvUBXdj0vGKgWTW8xbCc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  makefile = "Makefile";

  meta = {
    description = "Amiga emulator based on WinUAE";
    homepage = "https://github.com/libretro/libretro-uae";
    license = lib.licenses.gpl2Only;
  };
}
