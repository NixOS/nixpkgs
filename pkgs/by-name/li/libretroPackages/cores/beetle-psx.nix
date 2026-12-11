{
  lib,
  libGL,
  libGLU,
  fetchFromGitHub,
  mkLibretroCore,
  withHw ? false,
}:
mkLibretroCore {
  core = "mednafen-psx" + lib.optionalString withHw "-hw";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-27";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-27";
=======
  version = "0-unstable-2026-12-11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-11";
=======
  version = "0-unstable-2026-11-27";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "beetle-psx-libretro";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "b76bfc5f3ea1e4894aa4dda5682cb3326d977921";
    hash = "sha256-jnIqnViP2HXp2U1rYvYLFgugbF2R3+XYg3Yq9MHsKh8=";
=======
<<<<<<< HEAD
    rev = "b76bfc5f3ea1e4894aa4dda5682cb3326d977921";
    hash = "sha256-jnIqnViP2HXp2U1rYvYLFgugbF2R3+XYg3Yq9MHsKh8=";
=======
    rev = "fc934583efbb799a79ff90c952e8d9740fc1f1ac";
    hash = "sha256-6siXUZ6W0LfBJHomFj2pdvU6pMR/YhPmYDJ/SamyA4A=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "fc934583efbb799a79ff90c952e8d9740fc1f1ac";
    hash = "sha256-6siXUZ6W0LfBJHomFj2pdvU6pMR/YhPmYDJ/SamyA4A=";
=======
    rev = "b76bfc5f3ea1e4894aa4dda5682cb3326d977921";
    hash = "sha256-jnIqnViP2HXp2U1rYvYLFgugbF2R3+XYg3Yq9MHsKh8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  extraBuildInputs = lib.optionals withHw [
    libGL
    libGLU
  ];

  makefile = "Makefile";
  makeFlags = [
    "HAVE_HW=${if withHw then "1" else "0"}"
    "HAVE_LIGHTREC=1"
  ];

  meta = {
    description =
      "Port of Mednafen's PSX Engine core to libretro"
      + lib.optionalString withHw " (with hardware acceleration support)";
    homepage = "https://github.com/libretro/beetle-psx-libretro";
    license = lib.licenses.gpl2Only;
  };
}
