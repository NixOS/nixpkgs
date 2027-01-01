{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  clr,
  gfortran,
  hipblas-common,
  rocblas,
  rocsolver,
  rocsparse,
  rocprim,
  gtest,
  python3,
  openmp,
  pkg-config,
  openblas,
  buildTests ? false,
  buildBenchmarks ? false,
  buildSamples ? false,
  # for passthru.tests
  hipblas,
}:

# Can also use cuBLAS
stdenv.mkDerivation (finalAttrs: {
  pname = "hipblas";
  version = "10.0";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
  ]
  ++ lib.optionals buildTests [
    "test"
  ]
  ++ lib.optionals buildBenchmarks [
    "benchmark"
  ]
  ++ lib.optionals buildSamples [
    "sample"
  ];

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "rocm-libraries";
    tag = "therock-${finalAttrs.version}";
    sparseCheckout = [
      "projects/hipblas"
      "shared"
    ];
    hash = "sha256-/Pr+tj0uZaELnett+sRodpZdaKWE3uX96CKIOPvs5xI=";
  };
  sourceRoot = "${finalAttrs.src.name}/projects/hipblas";

  postPatch = ''
    substituteInPlace library/CMakeLists.txt \
      --replace-fail "find_package(Git REQUIRED)" ""
  '';

  nativeBuildInputs = [
    clr
    cmake
    gfortran
    pkg-config
    python3
  ];

  propagatedBuildInputs = [ hipblas-common ];

  buildInputs = [
    clr
    rocblas
    rocprim
    rocsparse
    rocsolver
    rocm-cmake
    openmp
  ]
  ++ lib.optionals buildTests [
    gtest
  ]
  ++ lib.optionals (buildTests || buildBenchmarks) [
    openblas
    python3.pkgs.pyyaml
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_CXX_COMPILER" (lib.getExe' clr "amdclang++"))
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeBool "BUILD_WITH_SOLVER" true)
    (lib.cmakeFeature "GPU_TARGETS" rocblas.amdgpu_targets)
  ]
  ++ lib.optionals (buildTests || buildBenchmarks) [
    (lib.cmakeBool "BLA_PREFER_PKGCONFIG" true)
    (lib.cmakeFeature "BLA_PKGCONFIG_BLAS" "openblas")
    (lib.cmakeFeature "BLA_PKGCONFIG_LAPACK" "openblas")
    # test cmake doesn't seem to propagate these flags
    (lib.cmakeFeature "CMAKE_C_FLAGS" "-I${lib.getDev openblas}/include")
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-I${lib.getDev openblas}/include")
  ]
  ++ lib.optionals buildTests [
    (lib.cmakeBool "BUILD_CLIENTS_TESTS" true)
  ]
  ++ lib.optionals buildBenchmarks [
    (lib.cmakeBool "BUILD_CLIENTS_BENCHMARKS" true)
  ]
  ++ lib.optionals buildSamples [
    (lib.cmakeBool "BUILD_CLIENTS_SAMPLES" true)
  ];

  postInstall =
    lib.optionalString buildTests ''
      mkdir -p $test/bin
      mv $out/bin/hipblas-test $test/bin
      # CTestTestfile.cmake
      mv $out/bin/hipblas $test/bin
    ''
    + lib.optionalString buildBenchmarks ''
      mkdir -p $benchmark/bin
      mv $out/bin/hipblas-bench $benchmark/bin
    ''
    + lib.optionalString buildSamples ''
      mkdir -p $sample/bin
      mv $out/bin/hipblas-example-* $sample/bin
      mv $out/bin/hipblas_* $sample/bin
    ''
    + lib.optionalString (buildTests || buildBenchmarks || buildSamples) ''
      rmdir $out/bin
    '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };
  passthru.tests.hipblas-tested = hipblas.override {
    buildTests = true;
    buildBenchmarks = true;
    buildSamples = true;
  };

  meta = {
    description = "ROCm BLAS marshalling library";
    homepage = "https://github.com/ROCm/rocm-libraries/tree/develop/projects/hipblas";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
