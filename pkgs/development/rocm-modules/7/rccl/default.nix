{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  rocm-smi,
  rocm-core,
  pkg-config,
  clr,
  gitMinimal,
  numactl,
  perl,
  hipify,
  python3,
  fmt,
  gtest,
  chrpath,
  roctracer,
  rocprofiler,
  rocprofiler-register,
  autoPatchelfHook,
  rdma-core,
  buildTests ? false,
  gpuTargets ? (clr.localGpuTargets or [ ]),
  # for passthru.tests
  rccl,
}:

let
  useAsan = buildTests;
  useUbsan = buildTests;
in
# Note: we can't properly test or make use of multi-node collective ops
# https://github.com/NixOS/nixpkgs/issues/366242 tracks kernel support
# kfd_peerdirect support which is on out-of-tree amdkfd in ROCm/ROCK-Kernel-Driver
# infiniband ib_peer_mem support isn't in the mainline kernel but is carried by some distros
stdenv.mkDerivation (finalAttrs: {
  pname = "rccl${clr.gpuArchSuffix}";
  version = "7.2.4";

  outputs = [
    "out"
  ]
  ++ lib.optionals buildTests [
    "test"
  ];

  patches = [
    ./rccl-test-missing-iomanip.diff
    ./fix_hw_reg_hw_id_gt_gfx10.patch
  ];

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "rccl";
    tag = "rocm-${finalAttrs.version}";
    # ext-src/mscclpp and ext-src/json, built and statically linked by cmake/MSCCLPP.cmake
    fetchSubmodules = true;
    hash = "sha256-r0W4XHflm3SnfMZshZSrlycXXEjtnt+Xd3/4Azhigck=";
  };

  requiredSystemFeatures = [ "big-parallel" ]; # Very resource intensive LTO

  nativeBuildInputs = [
    cmake
    rocm-cmake
    clr
    perl
    hipify
    python3
    pkg-config
    # cmake/MSCCLPP.cmake applies its patches to ext-src/mscclpp with `git apply`
    gitMinimal
    autoPatchelfHook # ASAN doesn't add rpath without this
  ];

  # libibverbs, libmlx5 and libionic are dlopen'd rather than DT_NEEDED, so they would not reach
  # the runpath. Losing them is quiet: RCCL logs at INFO and falls back to the socket transport.
  # (autoPatchelfHook only applies runtimeDependencies to executables)
  appendRunpaths = [ "${lib.getLib rdma-core}/lib" ];

  buildInputs = [
    rocm-smi
    fmt
    gtest
    roctracer
    rocprofiler
    rocprofiler-register
    # For the vendored MSCCL++
    numactl
    rdma-core
  ]
  ++ lib.optionals buildTests [
    chrpath
  ];

  cmakeFlags = [
    (lib.cmakeFeature "HIP_CLANG_NUM_PARALLEL_JOBS" "4")
    (lib.cmakeFeature "ROCM_PATH" clr.outPath)
    (lib.cmakeFeature "HIP_COMPILER" "${clr}/bin/amdclang++")
    (lib.cmakeFeature "CMAKE_CXX_COMPILER" "${clr}/bin/amdclang++")
    (lib.cmakeFeature "ROCM_PATCH_VERSION" rocm-core.ROCM_LIBPATCH_VERSION)
    (lib.cmakeFeature "ROCM_VERSION" rocm-core.ROCM_LIBPATCH_VERSION)
    (lib.cmakeBool "BUILD_BFD" false) # Can't get it to detect bfd.h
    # Not cmakeBool: src/device/generate.py only generates the MSCCL kernels for the literal "ON"
    (lib.cmakeFeature "ENABLE_MSCCL_KERNEL" "ON")

    # Only built for gfx942/gfx950 (dropped with a warning otherwise), opt-in at runtime with RCCL_MSCCLPP_ENABLE=1
    (lib.cmakeBool "ENABLE_MSCCLPP" true)

    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
  ]
  ++ lib.optionals (gpuTargets != [ ]) [
    # AMD can't make up their minds and keep changing which one is used in different projects.
    (lib.cmakeFeature "AMDGPU_TARGETS" (lib.concatStringsSep ";" gpuTargets))
    (lib.cmakeFeature "GPU_TARGETS" (lib.concatStringsSep ";" gpuTargets))
  ]
  ++ lib.optionals buildTests [
    (lib.cmakeBool "BUILD_TESTS" true)
  ];

  # -O2 and -fno-strict-aliasing due to UB issues in RCCL :c
  # Reported upstream
  env =
    let
      sanFlags = lib.optionals (useAsan || useUbsan) (
        [
          "-fno-gpu-sanitize"
          "-fsanitize=undefined"
        ]
        ++ lib.optionals useAsan [
          "-fsanitize=address"
          "-shared-libsan"
        ]
      );

      cflags = [
        "-I${clr}/include"
        "-I${roctracer}/include"
        "-O2"
        "-fno-strict-aliasing"
        "-fno-omit-frame-pointer"
        "-momit-leaf-frame-pointer"
      ]
      ++ sanFlags;
    in
    {
      CFLAGS = toString cflags;
      CXXFLAGS = toString cflags;
      LDFLAGS = toString sanFlags;
    };

  postPatch = ''
    patchShebangs src tools
    substituteInPlace CMakeLists.txt \
      --replace-fail \
        '${"\${HOST_OS_ID}"}' \
        '"ubuntu"' \
      --replace-fail \
        'target_include_directories(rccl PRIVATE ''${ROCM_SMI_INCLUDE_DIR})' \
        'target_include_directories(rccl PRIVATE ''${ROCM_SMI_INCLUDE_DIRS})'
  ''
  # Sub-project used to build the vendored MSCCL++; CMake 4 rejects a minimum below 3.5
  + ''
    substituteInPlace cmake/DownloadProject.CMakeLists.cmake.in \
      --replace-fail \
        "cmake_minimum_required(VERSION 2.8.2)" \
        "cmake_minimum_required(VERSION 3.10)"
  ''
  # HOST_OS_ID is read from /etc/os-release, which doesn't exist in the sandbox
  + lib.optionalString buildTests ''
    substituteInPlace test/CMakeLists.txt \
      --replace-fail \
        '${"\${HOST_OS_ID}"}' \
        '"ubuntu"'
  '';

  postInstall =
    # By soname: clr doesn't ship the ASan runtime, autoPatchelfHook finds it in compiler-rt
    lib.optionalString useAsan ''
      patchelf \
        --add-needed libclang_rt.asan-${stdenv.hostPlatform.parsed.cpu.name}.so \
        $out/lib/librccl.so
    ''
    + lib.optionalString buildTests ''
      mkdir -p $test/bin
      mv $out/bin/* $test/bin
      rmdir $out/bin
    '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };

  # This package with sanitizers + manual integration test binaries built
  # must be ran manually
  passthru.tests.rccl = rccl.override {
    buildTests = true;
  };

  meta = {
    description = "ROCm communication collectives library";
    homepage = "https://github.com/ROCm/rccl";
    license = with lib.licenses; [
      bsd2
      bsd3
    ];
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
