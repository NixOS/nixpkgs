{
  lib,
  stdenv,
  fetchFromGitHub,
  libGL,
  libGLU,
  libpng,
  mkLibretroCore,
  nasm,
}:
mkLibretroCore {
  core = "parallel-n64";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
  version = "0-unstable-2026-12-10";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-10";
=======
  version = "0-unstable-2026-12-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "parallel-n64";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "20a758a54a8db23fa4f2012be84964cc63cbcd6d";
    hash = "sha256-fiYKuIghP8dNgx6h01zQvpC1pEAHOuXTVbt9NaUnTz4=";
=======
<<<<<<< HEAD
    rev = "20a758a54a8db23fa4f2012be84964cc63cbcd6d";
    hash = "sha256-fiYKuIghP8dNgx6h01zQvpC1pEAHOuXTVbt9NaUnTz4=";
=======
    rev = "df52ac47ba39cc9708ce493cd046950d8a51c886";
    hash = "sha256-Z/2hsD1NbUihPWCdfRbrKp4n2Karuppkviz8fvsu8cY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "df52ac47ba39cc9708ce493cd046950d8a51c886";
    hash = "sha256-Z/2hsD1NbUihPWCdfRbrKp4n2Karuppkviz8fvsu8cY=";
=======
    rev = "20a758a54a8db23fa4f2012be84964cc63cbcd6d";
    hash = "sha256-fiYKuIghP8dNgx6h01zQvpC1pEAHOuXTVbt9NaUnTz4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  extraNativeBuildInputs = lib.optionals stdenv.hostPlatform.isx86 [ nasm ];

  extraBuildInputs = [
    libGLU
    libGL
    libpng
  ];
  makefile = "Makefile";
  makeFlags = [
    "HAVE_PARALLEL=1"
    "HAVE_PARALLEL_RSP=1"
    "ARCH=${stdenv.hostPlatform.parsed.cpu.name}"
  ];
  postPatch = lib.optionalString stdenv.hostPlatform.isAarch64 ''
    sed -i -e '1 i\CPUFLAGS += -DARM_FIX -DNO_ASM -DARM_ASM -DDONT_WANT_ARM_OPTIMIZATIONS -DARM64' Makefile \
    && sed -i -e 's,CPUFLAGS  :=,,g' Makefile
  '';

  meta = {
    description = "Parallel Mupen64plus rewrite for libretro";
    homepage = "https://github.com/libretro/parallel-n64";
    license = lib.licenses.gpl3Only;
  };
}
