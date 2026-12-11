{
  lib,
  SDL2,
  autoreconfHook,
  fetchFromGitHub,
  freetype,
  gettext,
  glib,
  libGL,
  libGLU,
  libmpeg2,
  libx11,
  libxi,
<<<<<<< HEAD
<<<<<<< HEAD
  lua5_2_compat,
=======
<<<<<<< HEAD
  lua5_2_compat,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  lua5_2_compat,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  openal,
  pkg-config,
  strip-nondeterminism,
  stdenv,
  zip,
  zlib,
  nix-update-script,
}:
<<<<<<< HEAD
<<<<<<< HEAD
let
  lua = lua5_2_compat;
in
=======
<<<<<<< HEAD
let
  lua = lua5_2_compat;
in
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
let
  lua = lua5_2_compat;
in
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

stdenv.mkDerivation (finalAttrs: {
  pname = "fsuae";
  version = "3.2.35";

  src = fetchFromGitHub {
    owner = "FrodeSolheim";
    repo = "fs-uae";
    rev = "v${finalAttrs.version}";
    hash = "sha256-e+Q+PC6Kpq3OBKsgoRvmu2p9dQfJeRCdFO1agXIGcU8=";
  };

  enableParallelBuilding = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    strip-nondeterminism
    zip
  ];

  buildInputs = [
    SDL2
    freetype
    gettext
    glib
    libGL
    libGLU
    libmpeg2
    libx11
    libxi
<<<<<<< HEAD
<<<<<<< HEAD
    lua
=======
<<<<<<< HEAD
    lua
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    lua
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    openal
    zlib
  ];

  # GCC 16 defaults to C++20, where std::numbers clashes with the
  # `numbers` array in src/statusline.cpp. Build with C++17 like older GCC.
  env.NIX_CFLAGS_COMPILE = "-std=gnu++17";

  strictDeps = true;

  # Make sure that the build timestamp is not included in the archive
  postFixup = ''
    strip-nondeterminism --type zip $out/share/fs-uae/fs-uae.dat
  '';

  passthru.updateScript = nix-update-script {
    # Upstream also tags development versions, only follow releases
    extraArgs = [ "--use-github-releases" ];
  };

  meta = {
    homepage = "https://fs-uae.net";
    description = "Accurate, customizable Amiga Emulator";
    longDescription = ''
      FS-UAE integrates the most accurate Amiga emulation code available from
      WinUAE. FS-UAE emulates A500, A500+, A600, A1200, A1000, A3000 and A4000
      models, but you can tweak the hardware configuration and create customized
      Amigas.
    '';
    license = lib.licenses.gpl2Plus;
    mainProgram = "fs-uae";
    maintainers = with lib.maintainers; [
      c4patino
    ];
    platforms = with lib.systems.inspect; patternLogicalAnd patterns.isx86 patterns.isLinux;
  };
})
