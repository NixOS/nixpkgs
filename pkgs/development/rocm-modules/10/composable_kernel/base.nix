{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  clr,
  rocminfo,
  python3,
  hipify,
  gitMinimal,
  gtest,
  jemalloc,
  zstd,
  buildTests ? false,
  buildExamples ? false,
  # limits prebuilt kernel selection to those needed for MIOPEN (currently "*conv*")
  # Other kernels can still be used if treating CK as a header only library
  # and building specific instances, as done with ck4inductor/torch
  miOpenReqLibsOnly ? true,
  withDeprecatedKernels ? false,
  dlKernels ? false,
  gpuTargets ? (
    clr.localGpuTargets or [
      "gfx900"
      "gfx906"
      "gfx908"
      "gfx90a"
      "gfx942"
      "gfx950"
      "gfx10-3-generic"
      "gfx11-generic"
      "gfx12-generic"
    ]
  ),
}:
let
  projectRoot = "projects/composablekernel";
in
stdenv.mkDerivation (finalAttrs: {
  preBuild = ''
    echo "This derivation isn't intended to be built directly and only exists to be overridden and built in chunks";
    exit 1
  '';

  # copy so build doesn't fail on unwritable gtest directory
  preConfigure = lib.optionalString buildTests ''
    cp -r ${gtest.src} test/googletest-src
  '';

  pname = "composable_kernel_base";
  version = "10.0";

  outputs = [
    "out"
  ]
  ++ lib.optionals buildTests [
    "test"
  ]
  ++ lib.optionals buildExamples [
    "example"
  ];

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "rocm-libraries";
    tag = "therock-${finalAttrs.version}";
    sparseCheckout = [
      projectRoot
      "shared"
    ];
    hash = "sha256-zwJ8jPv9gtMc0PHNQuu6R0kgO59uDfPtrVZ8Tv3Wwjs=";
  };
  sourceRoot = "${finalAttrs.src.name}/${projectRoot}";

  nativeBuildInputs = [
    # Deliberately not using ninja
    # because we're jankily composing build outputs from multiple drvs
    # ninja won't believe they're up to date
    gitMinimal
    cmake
    rocminfo
    clr
    hipify
    zstd
    python3
  ];

  buildInputs = [
    rocm-cmake
    clr
    zstd
  ];

  strictDeps = true;
  enableParallelBuilding = true;
  env.ROCM_PATH = clr;
  # Speed up build by ~7% with jemalloc (template torture test workload means allocation heavy clang invocations)
  env.LD_PRELOAD = "${jemalloc}/lib/libjemalloc.so";
  env.MALLOC_CONF = "background_thread:true,metadata_thp:auto,dirty_decay_ms:10000,muzzy_decay_ms:10000";

  cmakeFlags = [
    (lib.cmakeBool "DISABLE_DPP_KERNELS" true)
    (lib.cmakeBool "CK_TIME_KERNEL" false)
    (lib.cmakeFeature "CMAKE_MODULE_PATH" "${clr}/hip/cmake")
    # CK_USE_CODEGEN Required for migraphx which uses device_gemm_multiple_d.hpp
    # but migraphx requires an incompatible fork of CK and fails anyway
    # "-DCK_USE_CODEGEN=ON"
    # It might be worth skipping fp64 in future with this:
    # "-DDTYPES=fp32;fp16;fp8;bf16;int8"
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeBool "BUILD_DEV" false)
    (lib.cmakeBool "BUILD_MHA_LIB" true)
    (lib.cmakeFeature "ROCM_PATH" clr.outPath)
    (lib.cmakeBool "ENABLE_CLANG_CPP_CHECKS" false)
    (lib.cmakeFeature "CMAKE_HIP_COMPILER_ROCM_ROOT" clr.outPath)

    # FP8 can build for 908/90a but very slow build
    # and produces unusably slow kernels that are huge
    (lib.cmakeFeature "CK_USE_FP8_ON_UNSUPPORTED_ARCH" "OFF")
  ]
  ++ lib.optionals (!(buildTests || buildExamples)) [
    # test require MIOPEN_REQ_LIBS_ONLY to be false to build
    (lib.cmakeBool "MIOPEN_REQ_LIBS_ONLY" miOpenReqLibsOnly)
    (lib.cmakeBool "BUILD_MHA_LIB" (!miOpenReqLibsOnly))
    (lib.cmakeBool "DISABLE_DL_KERNELS" (!dlKernels))
  ]
  ++ lib.optionals (gpuTargets != [ ] && !(buildTests || buildExamples)) [
    # We intentionally set GPU_ARCHS and not AMD/GPU_TARGETS
    # per readme this is required if archs are dissimilar
    # In rocm-6.3.x not setting any arch flag worked
    # but setting dissimilar arches always failed
    (lib.cmakeFeature "GPU_ARCHS" (lib.concatStringsSep ";" gpuTargets))
  ]
  ++ lib.optionals (buildTests || buildExamples) [
    # Flags required for tests to build
    (lib.cmakeFeature "GPU_TARGETS" (lib.concatStringsSep ";" gpuTargets))
    (lib.cmakeBool "MIOPEN_REQ_LIBS_ONLY" false)

    # make sure not to build the expensive target
    (lib.cmakeBool "BUILD_MHA_LIB" false)
    (lib.cmakeBool "DISABLE_DL_KERNELS" true)
    (lib.cmakeBool "BUILD_CK_TILE_FMHA_TESTS" true)
    (lib.cmakeBool "BUILD_CK_TILE_ENGINE_TESTS" true)
  ]
  ++ lib.optionals buildTests [
    (lib.cmakeBool "BUILD_TESTING" true)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_GTEST" "googletest-src")
  ];

  patches = [
    # Hacky fix for failure for some targets when all targets are selected out
    # for a non-optional at link time kernel
    ./fix-empty-offload-targets.diff
  ];

  postPatch =
    # Reduce configure time by preventing thousands of clang-tidy targets being added
    # We will never call them
    # Never build profiler
    ''
      substituteInPlace library/src/utility/CMakeLists.txt library/src/tensor_operation_instance/gpu/CMakeLists.txt \
        --replace-fail clang_tidy_check '#clang_tidy_check'
      substituteInPlace CMakeLists.txt \
        --replace-fail "add_subdirectory(profiler)" ""
      substituteInPlace cmake/EnableCompilerWarnings.cmake \
        --replace-fail "-Werror" ""
    ''
    + lib.optionalString (!withDeprecatedKernels) ''
      substituteInPlace include/ck/ck.hpp \
        --replace-fail "CK_BUILD_DEPRECATED 1" "CK_BUILD_DEPRECATED 0"
    ''
    # Optionally remove tests
    + lib.optionalString (!buildTests) ''
      substituteInPlace CMakeLists.txt \
        --replace-fail "add_subdirectory(test)" ""
      substituteInPlace codegen/CMakeLists.txt \
        --replace-fail "include(ROCMTest)" ""
    ''
    # Optionally remove examples
    + lib.optionalString (!buildExamples) ''
      substituteInPlace CMakeLists.txt \
        --replace-fail "add_subdirectory(example)" ""
    '';

  postInstall =
    lib.optionalString buildTests ''
      mkdir -p $test/bin
      mv $out/bin/test_* $test/bin
    ''
    + lib.optionalString buildExamples ''
      mkdir -p $example/bin
      mv $out/bin/example_* $example/bin
    '';

  passthru = {
    inherit gpuTargets miOpenReqLibsOnly dlKernels;
    composable_kernel_src = "${finalAttrs.src}/${projectRoot}";

    updateScript = rocmUpdateScript { inherit finalAttrs; };
    #https://github.com/ROCm/rocm-libraries/blob/therock-10.0/projects/composablekernel/profiler/src/CMakeLists.txt#L265C35-L265C48
    anySupportedGfxTarget = lib.lists.any (
      s:
      lib.strings.hasPrefix "gfx9" s || lib.strings.hasPrefix "gfx11" s || lib.strings.hasPrefix "gfx12" s
    ) gpuTargets;
    anyMfmaTarget =
      (lib.lists.intersectLists gpuTargets [
        "gfx908"
        "gfx90a"
        "gfx942"
        "gfx950"
      ]) != [ ];
  };

  meta = {
    description = "Performance portable programming model for machine learning tensor operators";
    homepage = "https://github.com/ROCm/rocm-libraries/tree/develop/projects/composablekernel";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
    broken = true; # this base package shouldn't be built directly
  };
})
