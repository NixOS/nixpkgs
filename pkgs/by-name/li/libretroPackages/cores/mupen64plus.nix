{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  libGL,
  libGLU,
  libpng,
  mkLibretroCore,
  nasm,
  libx11,
}:
mkLibretroCore {
  core = "mupen64plus-next";
  version = "0-unstable-2026-11-24";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mupen64plus-libretro-nx";
    rev = "8623e490a8773fcb6c10f424cebbdb0ac44e88ea";
    hash = "sha256-Got4Q50hRuNZYx3fN86vv9ZSiu2M11bfr0vEtaFxzco=";
  };

  # Fix for GCC 14
  # https://github.com/libretro/mupen64plus-libretro-nx/pull/526
  patches = [
    (fetchpatch2 {
      name = "minizip-avoid_trying_to_compile_problematic_code.patch";
      url = "https://github.com/libretro/mupen64plus-libretro-nx/commit/2b05477dd9cd99e7f9425f58cb544f454fc0d813.patch?full_index=1";
      hash = "sha256-Q0yymeS6taeFRt6BH6IX5q1SDUMh2Zn3mFpdJguyk9M=";
    })
    (fetchpatch2 {
      name = "EmuThread-align_with_co_create()_and_pthread_create().patch";
      url = "https://github.com/libretro/mupen64plus-libretro-nx/commit/26dfd670ffdd5ed6a03e6704dc73f82c13d81dd9.patch?full_index=1";
      hash = "sha256-BraCR/b8DTmVAWrUxiXp9nxBYvTpTW9OQAt8TP1eusI=";
    })
    (fetchpatch2 {
      name = "Fix_compilation_of_bundled_libzlib.patch";
      url = "https://github.com/libretro/mupen64plus-libretro-nx/commit/3c3e7fbc70b8f533c09c964cf468ba5e8d61351c.patch?full_index=1";
      hash = "sha256-PCJLNYhhccnWLcnPaHL6tz+5qdjogJRYfzZIh3r+Vlk=";
    })
  ];

  # fp.h is a header of the classic Mac OS
  postPatch = ''
    substituteInPlace custom/dependencies/libpng/pngpriv.h \
      --replace-fail "defined(__SC__) || defined(TARGET_OS_MAC)" "defined(__SC__)"
  '';

  extraNativeBuildInputs = [
    nasm
  ];
  extraBuildInputs = [
    libGLU
    libGL
    libpng
    libx11
  ];
  makefile = "Makefile";
  makeFlags = [
    "HAVE_PARALLEL_RDP=1"
    "HAVE_PARALLEL_RSP=1"
    "HAVE_THR_AL=1"
    "LLE=1"
  ]
  # The dynarec doesn't support darwin
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    "WITH_DYNAREC=${stdenv.hostPlatform.parsed.cpu.name}"
  ];

  # The bundled zlib defines fdopen to NULL on darwin
  env.NIX_CFLAGS_COMPILE = "-Dfdopen=fdopen";

  meta = {
    description = "Libretro port of Mupen64 Plus";
    homepage = "https://github.com/libretro/mupen64plus-libretro-nx";
    license = lib.licenses.gpl3Only;
  };
}
