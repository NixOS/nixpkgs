{
  lib,
  stdenv,
  fetchFromGitHub,
  libGL,
  libGLU,
  libpng,
  mkLibretroCore,
  nasm,
  perl,
}:
mkLibretroCore {
  core = "parallel-n64";
  version = "0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "parallel-n64";
    rev = "ab94e96d1ace3648ffaa4a866ac106ea249404dd";
    hash = "sha256-B8WGM36PkEVww2gbUjd8Yuor5B7s7o4n6oOzSgUQrvA=";
  };

  extraNativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isx86 [ nasm ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ perl ];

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
  postPatch = lib.optionalString (stdenv.hostPlatform.isAarch64 && stdenv.hostPlatform.isLinux) ''
    sed -i -e '1 i\CPUFLAGS += -DARM_FIX -DNO_ASM -DARM_ASM -DDONT_WANT_ARM_OPTIMIZATIONS -DARM64' Makefile \
    && sed -i -e 's,CPUFLAGS  :=,,g' Makefile
  '';

  meta = {
    description = "Parallel Mupen64plus rewrite for libretro";
    homepage = "https://github.com/libretro/parallel-n64";
    license = lib.licenses.gpl3Only;
  };
}
