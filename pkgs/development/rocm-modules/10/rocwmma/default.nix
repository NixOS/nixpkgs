{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  amdsmi,
  clr,
  openmp,
  gtest,
  rocblas,
  callPackage,
  buildTests ? false,
  buildExtendedTests ? false,
  buildBenchmarks ? false,
  buildSamples ? false,
  gpuTargets ? clr.localGpuTargets or [ ],
  # for tests
  rocwmma,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rocwmma${clr.gpuArchSuffix}";
  version = "10.0";

  outputs = [
    "out"
  ]
  ++ lib.optionals (buildTests || buildBenchmarks) [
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
      "projects/rocwmma"
      "shared"
    ];
    hash = "sha256-vN0s7lDUK9lEi3jClGZzouWi9Vej0v/gsTe707m+oE0=";
  };
  sourceRoot = "${finalAttrs.src.name}/projects/rocwmma";

  nativeBuildInputs = [
    cmake
    rocm-cmake
    clr
  ];

  buildInputs = [
    openmp
  ]
  ++ lib.optionals (buildTests || buildBenchmarks) [
    amdsmi
    gtest
    rocblas
  ];

  # The gemm test TUs are extremely memory heavy. Limit parallelism to avoid running out of memory
  preConfigure = lib.optionalString buildExtendedTests ''
    MEM_GB_TOTAL=$(awk '/MemTotal/ { printf "%d \n", $2/1024/1024 }' /proc/meminfo)
    MEM_GB_AVAILABLE=$(awk '/MemAvailable/ { printf "%d \n", $2/1024/1024 }' /proc/meminfo)
    APPX_GB=$((MEM_GB_AVAILABLE > MEM_GB_TOTAL ? MEM_GB_TOTAL : MEM_GB_AVAILABLE))
    GB_PER_CORE=6
    MAX_CORES=$((APPX_GB/GB_PER_CORE))
    if [ "$MAX_CORES" -lt 1 ]; then MAX_CORES=1; fi
    export NIX_BUILD_CORES="$((NIX_BUILD_CORES > MAX_CORES ? MAX_CORES : NIX_BUILD_CORES))"
    echo "Capped NIX_BUILD_CORES to $NIX_BUILD_CORES based on available mem: $APPX_GB GB (using $GB_PER_CORE GB/core)"
  '';

  cmakeFlags = [
    "-DROCWMMA_BUILD_TESTS=${if buildTests || buildBenchmarks then "ON" else "OFF"}"
    "-DROCWMMA_BUILD_SAMPLES=${if buildSamples then "ON" else "OFF"}"
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
  ]
  ++ lib.optionals (gpuTargets != [ ]) [
    "-DGPU_TARGETS=${lib.concatStringsSep ";" gpuTargets}"
  ]
  ++ lib.optionals buildExtendedTests [
    "-DROCWMMA_BUILD_EXTENDED_TESTS=ON"
  ]
  ++ lib.optionals buildBenchmarks [
    "-DROCWMMA_BUILD_BENCHMARK_TESTS=ON"
    "-DROCWMMA_BENCHMARK_WITH_ROCBLAS=ON"
  ]
  ++ lib.optionals (buildTests || buildBenchmarks) [
    "-DROCWMMA_USE_SYSTEM_GOOGLETEST=ON"
  ];

  postInstall =
    lib.optionalString (buildTests || buildBenchmarks) ''
      mkdir -p $test/bin
      mv $out/bin/rocwmma $test/bin
      mv $out/bin/rocwmma_regression_tests $test/bin
      mv $out/bin/{*_test,*-validate} $test/bin
    ''
    + lib.optionalString buildBenchmarks ''
      mkdir -p $benchmark/bin
      mv $out/bin/*-bench $benchmark/bin
    ''
    + lib.optionalString buildSamples ''
      mkdir -p $sample/bin
      mv $out/bin/simple_* $sample/bin
      mv $out/bin/perf_* $sample/bin
    ''
    + lib.optionalString (buildTests || buildBenchmarks || buildSamples) ''
      rm -rf $out/bin
    '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };
  passthru.tests.rocwmmaTested = rocwmma.override {
    buildTests = true;
    buildExtendedTests = false;
    buildBenchmarks = true;
    buildSamples = true;
  };
  passthru.impureTests = {
    gemm-validate = callPackage ./test-gemm-validate.nix {
      rocwmma = rocwmma.override {
        buildTests = true;
        buildExtendedTests = true;
      };
    };
  };

  meta = {
    description = "Mixed precision matrix multiplication and accumulation";
    homepage = "https://github.com/ROCm/rocm-libraries/tree/develop/projects/rocwmma";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
