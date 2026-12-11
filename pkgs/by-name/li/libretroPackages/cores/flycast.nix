{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  cmake,
  libGL,
  libGLU,
}:
mkLibretroCore {
  core = "flycast";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-02";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-02";
=======
  version = "0-unstable-2026-12-12";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-12";
=======
  version = "0-unstable-2026-12-02";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "flyinghead";
    repo = "flycast";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "ecd369ff8dc5f41c450b88ef11bc0aed091bb064";
    hash = "sha256-V3BtZR10f8PET/hUB9F1Y30lEIoNY0/VmpBq6iGtUic=";
=======
<<<<<<< HEAD
    rev = "ecd369ff8dc5f41c450b88ef11bc0aed091bb064";
    hash = "sha256-V3BtZR10f8PET/hUB9F1Y30lEIoNY0/VmpBq6iGtUic=";
=======
    rev = "3ca60892cc2d852cec41a49f9398ec0cf22ed15b";
    hash = "sha256-77VchoBnMh3y722XhAlK8RLNZQyUjKWMhrcg00+DmIc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "3ca60892cc2d852cec41a49f9398ec0cf22ed15b";
    hash = "sha256-77VchoBnMh3y722XhAlK8RLNZQyUjKWMhrcg00+DmIc=";
=======
    rev = "ecd369ff8dc5f41c450b88ef11bc0aed091bb064";
    hash = "sha256-V3BtZR10f8PET/hUB9F1Y30lEIoNY0/VmpBq6iGtUic=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [ cmake ];
  extraBuildInputs = [
    libGL
    libGLU
  ];
  cmakeFlags = [ "-DLIBRETRO=ON" ];
  makefile = "Makefile";

  meta = {
    description = "Flycast libretro port";
    homepage = "https://github.com/flyinghead/flycast";
    license = lib.licenses.gpl2Only;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
