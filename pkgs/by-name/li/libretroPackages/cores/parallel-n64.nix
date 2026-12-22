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
  version = "0-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "parallel-n64";
    rev = "ebb4555689f270f952c6397debb3f02fb2fe6c88";
    hash = "sha256-zAt/LTdSF6kuNoOcEphYKxeAxGPqzR/oHBLjcJp8I5o=";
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
