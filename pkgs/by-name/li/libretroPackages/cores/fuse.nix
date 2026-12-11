{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "fuse";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
  version = "0-unstable-2026-12-02";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-02";
=======
  version = "0-unstable-2026-12-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "fuse-libretro";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "39559bf211b1e9ede352898957f931f404a74fbc";
    hash = "sha256-pCgzCVP4bIowvyIq6cVma8+mtBYUKNLZWRs0qpOxKAQ=";
=======
<<<<<<< HEAD
    rev = "39559bf211b1e9ede352898957f931f404a74fbc";
    hash = "sha256-pCgzCVP4bIowvyIq6cVma8+mtBYUKNLZWRs0qpOxKAQ=";
=======
    rev = "17dc5532aa29448a764a922a1b99f57d5e308dde";
    hash = "sha256-9MjPwYuAbpiItLe21RUqA+mjOaTC/SmhBNyEBcoLdiY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "17dc5532aa29448a764a922a1b99f57d5e308dde";
    hash = "sha256-9MjPwYuAbpiItLe21RUqA+mjOaTC/SmhBNyEBcoLdiY=";
=======
    rev = "39559bf211b1e9ede352898957f931f404a74fbc";
    hash = "sha256-pCgzCVP4bIowvyIq6cVma8+mtBYUKNLZWRs0qpOxKAQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "Port of the Fuse Unix Spectrum Emulator to libretro";
    homepage = "https://github.com/libretro/fuse-libretro";
    license = lib.licenses.gpl3Only;
  };
}
