{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  clr,
  gtest,
  gbenchmark,
  python3,
  fetchpatch2,
  amdsmi,
  buildTests ? false,
  buildBenchmarks ? false,
  gpuTargets ? clr.localGpuTargets or [ ],
  # for test
  rocprim,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rocprim${clr.gpuArchSuffix}";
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
      "projects/rocprim"
      "shared"
    ];
    hash = "sha256-/gJGCykUvowsXGmwUCljzvLDaaLMczsLCKxQIIjNzKI=";
  };
  sourceRoot = "${finalAttrs.src.name}/projects/rocprim";

  nativeBuildInputs = [
    cmake
    rocm-cmake
    clr
  ];

  buildInputs =
    lib.optionals buildTests [
      gtest
      python3
      python3.pkgs.pyyaml
    ]
    ++ lib.optionals buildBenchmarks [
      gbenchmark
      amdsmi
    ];

  patches =
    lib.optionals buildTests [
      # should be removalable during 10.3
      (fetchpatch2 {
        name = "rocm-libraries pr 14753 - guard int128 for gcc 16";
        url = "https://github.com/ROCm/rocm-libraries/commit/2474983bf1b3b928c362b795306896c5354ca443.patch?full_index=1";
        hash = "sha256-VdXzqP1Z/SHPNCGjnpnENPcgfbFWmu5NN5Vu/FsE/s0=";
        stripLen = 2;
      })
    ]
    ++ lib.optionals buildBenchmarks [
      ./0001-fix-amd-smi-lookup.patch
    ];

  cmakeFlags = [
    "-DHIP_CXX_COMPILER=amdclang++"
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
  ]
  ++ lib.optionals buildBenchmarks [
    "-DBUILD_BENCHMARK=ON"
  ];

  postInstall =
    lib.optionalString buildTests ''
      mkdir -p $test/bin
      mv $out/bin/test_* $test/bin
      mv $out/bin/rocprim $test/bin
    ''
    + lib.optionalString buildBenchmarks ''
      mkdir -p $benchmark/bin
      mv $out/bin/benchmark_* $benchmark/bin
    ''
    + lib.optionalString (buildTests || buildBenchmarks) ''
      rmdir $out/bin
    '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };
  passthru.tests.rocprimTested = rocprim.override {
    buildTests = true;
    buildBenchmarks = true;
  };

  meta = {
    description = "ROCm parallel primitives";
    homepage = "https://github.com/ROCm/rocm-libraries/tree/develop/projects/rocprim";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
