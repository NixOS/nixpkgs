{
  cmake,
  fetchFromGitHub,
  fetchzip,
  lib,
  pkg-config,
  simde,
  stdenv,
}:

let
  # Manticore vendors columnar as a git submodule (`mcl`); this is the commit pinned by Manticore's tag.
  columnarRev = "12f86b4299dcef1495972838b76931bf46e4426f";
  columnarSource = fetchFromGitHub {
    owner = "manticoresoftware";
    repo = "columnar";
    rev = columnarRev;
    hash = "sha256-pIB3wqDYfs+Oppa9BATLVw6J7TnIwfxi4tXUA33QMaE=";
  };
  hnswlib = stdenv.mkDerivation (finalAttrs: {
    pname = "hnswlib";
    version = "65c9db8c2c049c6d64318a137c553e06bc3deb5e"; # see HNSW_GITHUB in columnar's cmake/GetHNSW.cmake
    src = fetchFromGitHub {
      owner = "manticoresoftware";
      repo = "hnswlib";
      rev = "65c9db8c2c049c6d64318a137c553e06bc3deb5e";
      hash = "sha256-32fML4qBYUGbo9v2MEfSHor9IMJYhGKrNfwIdXCPFLM=";
    };
    nativeBuildInputs = [
      cmake
      pkg-config
    ];
    meta = {
      description = "Header-only C++/python library for fast approximate nearest neighbors";
      homepage = "https://github.com/nmslib/hnswlib";
      license = lib.licenses.asl20;
      platforms = lib.platforms.all;
    };
  });
  pgm-index = stdenv.mkDerivation (finalAttrs: {
    pname = "pgm-index";
    version = "pgm_2022_08_02"; # see PGM_GITHUB in columnar's cmake/GetPGM.cmake
    src = fetchFromGitHub {
      owner = "manticoresoftware";
      repo = "PGM-index";
      rev = "5a5a763c7c07e56f56fd33137dcee9f1b3c3b640";
      hash = "sha256-p8CjY9r1TEi91HBac9rZ39Yae2XuNh2yQWbo65n90jU=";
    };
    nativeBuildInputs = [
      cmake
      pkg-config
    ];
    # Use the custom CMakeLists.txt from columnar
    postPatch = ''
      cp ${columnarSource}/pgm/CMakeLists.txt CMakeLists.txt
    '';
    meta = {
      description = "Piecewise Geometric Model index - a fast and space-efficient data structure";
      homepage = "https://github.com/gvinciguerra/PGM-index";
      license = lib.licenses.asl20;
      platforms = lib.platforms.all;
    };
  });
  streamvbyte = stdenv.mkDerivation (finalAttrs: {
    pname = "streamvbyte";
    version = "efdd9dace81a4a8f844267631879b500c6d913cf"; # see SVB_GITHUB in columnar's cmake/GetStreamvbyte.cmake
    src = fetchFromGitHub {
      owner = "manticoresoftware";
      repo = "streamvbyte";
      rev = finalAttrs.version;
      hash = "sha256-a9E1aWBY/P7wI+kgHqhEiD3THctFfeFcy658RcNpHfQ=";
    };
    nativeBuildInputs = [
      cmake
      pkg-config
    ];
    # Enable SSE4.1 on x86_64 to avoid GCC 14 target attribute issues
    env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isx86_64 "-msse4.1";
    # Use the custom CMakeLists.txt from columnar
    postPatch = ''
      cp ${columnarSource}/streamvbyte/CMakeLists.txt CMakeLists.txt
    '';
    meta = {
      description = "Fast integer compression library using StreamVByte encoding";
      homepage = "https://github.com/manticoresoftware/streamvbyte/";
      license = lib.licenses.asl20;
      platforms = lib.platforms.all;
    };
  });
  fastpfor = stdenv.mkDerivation (finalAttrs: {
    pname = "fastpfor";
    version = "simde"; # see FP_GITHUB in columnar's cmake/GetFastPFor.cmake
    src = fetchFromGitHub {
      owner = "manticoresoftware";
      repo = "FastPFor";
      rev = "5f6b7df8f0dba402bb616a81ca510bfeb04c42ce";
      hash = "sha256-O9nqgsZKT+q9dHdh2RahF1U8KXCmDp0ld7hNvVREM8k=";
    };
    nativeBuildInputs = [
      cmake
      pkg-config
    ];
    buildInputs = [ simde ];
    # Enable SSE3/SSSE3/SSE4.1 on x86_64 to avoid GCC 14 target attribute issues
    # (Columnar's custom libfastpfor/CMakeLists.txt comments these out. I think get away with it because they just build with clang?)
    env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isx86_64 "-msse3 -mssse3 -msse4.1";

    # Columnar uses its own version of CMakeLists.txt to compile libfastpfor
    prePatch = ''
      cp ${columnarSource}/libfastpfor/CMakeLists.txt CMakeLists.txt
    '';
    patches = [ ./fastpfor-cmake-policy.patch ];
    postPatch = ''
      # Use nixpkgs simde rather than FetchContent-ing from github
      sed -i '/Add simde for arm/,/FetchContent_GetProperties ( simde )/c\
        message(STATUS "Using nixpkgs simde for arm")\n\
        set(simde_SOURCE_DIR "${simde.src}")\n\
        set(simde_POPULATED 1)\n\
      ' CMakeLists.txt
    '';
    meta = {
      description = "Fast integer compression";
      homepage = "https://github.com/manticoresoftware/FastPFor/";
      license = lib.licenses.asl20;
      platforms = lib.platforms.all;
    };
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "manticore-columnar";
  # The pinned commit is 2 commits after the 14.5.8 tag (and before 14.5.9)
  version = "14.5.8-unstable-2026-11-16";

  src = columnarSource;
  nativeBuildInputs = [
    cmake
  ];
  buildInputs = [
    fastpfor
    hnswlib
    pgm-index
    streamvbyte
  ];

  cmakeFlags = [
    "-DSKIP_KNN=ON" # Skip KNN & embeddings for now
  ];
  postPatch = ''
    # I've failed to get avx compiled, skip it for now.
    sed -i '/set (ADD_AVX_BUILDS 1)/d' CMakeLists.txt

    # Fill in the version, as upstream's release workflow does
    substituteInPlace CMakeLists.txt --replace-fail "project ( columnar VERSION 0.0.0 )" "project ( columnar VERSION ${lib.head (lib.splitString "-" finalAttrs.version)} )"
  '';

  meta = {
    description = "Manticore Columnar Library - columnar storage and secondary indexes library for Manticore Search";
    homepage = "https://github.com/manticoresoftware/columnar";
    license = lib.licenses.asl20;
  };
})
