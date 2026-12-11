{
  lib,
  stdenv,
  fetchurl,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  bashNonInteractive,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bashNonInteractive,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cmake,
  freetype,
  gfortran,
  openssl,
  libnsl,
  motif,
  libxt,
  libxft,
  libxaw,
  libx11,
  libxcrypt,
}:

stdenv.mkDerivation rec {
  version = "2025.09.18.4";
  pname = "cernlib";
  year = lib.versions.major version;

  src = fetchurl {
    urls = [
      "https://ftp.riken.jp/cernlib/download/${year}_source/tar/cernlib-cernlib-${version}-free.tar.gz"
      "https://cernlib.web.cern.ch/download/${year}_source/tar/cernlib-cernlib-${version}-free.tar.gz"
    ];
    hash = "sha256-zhLZlR0CUtPPYr+99JpFnJ1er+L7YcoRLi5hKLERqR4=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "find_program ( SED NAMES gsed" "find_program ( SED NAMES sed"

    # gfortran 16 Fortran 2023 SPLIT intrinsic shadows DIVON SPLIT unless declared EXTERNAL.
    # https://github.com/gcc-mirror/gcc/commit/fa6c9c2e483ba1707b6ac83010e4ae47c9100b21
    substituteInPlace mathlib/gen/divon/recpar.F \
      --replace-fail "      LOGICAL TERMNL" $'      LOGICAL TERMNL\n      EXTERNAL SPLIT'

    # termio.h is not found. Use the POSIX header
    substituteInPlace packlib/cspack/tcpaw/tcpaw.c \
      --replace-fail "#include <termio.h>" "#include <termios.h>" \
      --replace-fail "struct termio" "struct termios"
  '';

  # gfortran warning's on iframework messes with CMake's check_fortran_compiler_flag
  # see also https://github.com/NixOS/nixpkgs/issues/27218
  preConfigure = ''
    export NIX_CFLAGS_COMPILE="$(echo $NIX_CFLAGS_COMPILE | sed 's|-iframework [^ ]*||g')"
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [ cmake ];
  buildInputs = [
    freetype
    gfortran
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    gfortran
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of cernlib and paw scripts
    freetype
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nativeBuildInputs = [ cmake ];
  buildInputs = [
    freetype
    gfortran
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    openssl
    libx11
    libxaw
    libxft
    libxt
    libxcrypt
    motif
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux libnsl;

  setupHook = ./setup-hook.sh;

  meta = {
    homepage = "http://cernlib.web.cern.ch";
    description = "Legacy collection of libraries and modules for data analysis in high energy physics";
    platforms = [
      "aarch64-linux"
      "i686-linux"
      "riscv64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [ veprbl ];
    license = lib.licenses.gpl2;
  };
}
