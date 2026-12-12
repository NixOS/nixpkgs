{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  rocprim,
  clr,
  gtest,
  sqlite,
  gbenchmark,
  rocrand,
  buildTests ? false,
  buildBenchmarks ? false,
  gpuTargets ? clr.localGpuTargets or [ ],
  # for tests
  rocthrust,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rocthrust${clr.gpuArchSuffix}";
  version = "10.0";

  outputs = [
    "out"
  ]
  ++ lib.optionals buildTests [
    "test"
  ]
  ++ lib.optionals buildBenchmarks [
    "benchmark"
  ];

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "rocm-libraries";
    tag = "therock-${finalAttrs.version}";
    sparseCheckout = [
      "projects/rocthrust"
      "shared"
    ];
    hash = "sha256-C2jS7pCwjhmArhNgY6unYcdZ5OA04nzRjt1f93DAbp8=";
  };
  sourceRoot = "${finalAttrs.src.name}/projects/rocthrust";

  nativeBuildInputs = [
    cmake
    rocm-cmake
    rocprim
    clr
  ];

  buildInputs =
    lib.optionals buildTests [
      gtest
      sqlite
    ]
    ++ lib.optionals buildBenchmarks [
      gbenchmark
      rocrand
    ];

  cmakeFlags = [
    "-DHIP_ROOT_DIR=${clr}"
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
  ]
  ++ lib.optionals (gpuTargets != [ ]) [
    "-DAMDGPU_TARGETS=${lib.concatStringsSep ";" gpuTargets}"
  ]
  ++ lib.optionals buildTests [
    "-DBUILD_TEST=ON"
    "-DSQLITE_USE_SYSTEM_PACKAGE=ON"
  ]
  ++ lib.optionals buildBenchmarks [
    "-DBUILD_BENCHMARK=ON"
  ];

  postInstall =
    lib.optionalString buildTests ''
      mkdir -p $test/bin
      mv $out/bin/{test_*,*.hip} $test/bin
    ''
    + lib.optionalString buildBenchmarks ''
      mkdir -p $benchmark/bin
      mv $out/bin/benchmark_* $benchmark/bin
    ''
    + lib.optionalString (buildTests || buildBenchmarks) ''
      rm -rf $out/bin
    '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };
  passthru.tests.rocthrustTested = rocthrust.override {
    buildTests = true;
    buildBenchmarks = true;
  };

  meta = {
    description = "ROCm parallel algorithm library";
    homepage = "https://github.com/ROCm/rocm-libraries/tree/develop/projects/rocthrust";
    license = lib.licenses.asl20;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
