{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  cmake,
  gitMinimal,
  rocm-cmake,
  clr,
  python3,
  ninja,
  xz,
  writableTmpDirAsHomeHook,
  pkg-config,
  gpuTargets ? clr.localGpuTargets or clr.gpuTargets,
  # for passthru.tests
  aotriton,
  hello,
}:
let
  supportedTargets = lib.lists.intersectLists [
    # aotriton GPU support list:
    # https://github.com/ROCm/aotriton/blob/main/v2python/gpu_targets.py
    "gfx90a"
    "gfx942"
    "gfx950"
    # some gfx1100 kernels fail with error: branch size exceeds simm16
    # but build proceeds and those ops will fallback so it's ok
    "gfx1100"
    "gfx1101"
    "gfx1102"
    "gfx1103"
    "gfx1150"
    "gfx1151"
    "gfx1152"
    "gfx1153"
    "gfx1200"
    "gfx1201"
    "gfx1250"
  ] gpuTargets;
  anySupportedTargets = supportedTargets != [ ];
  # Pick a single arbitrary target to speed up shim build when we can't support our target
  supportedTargets' =
    if anySupportedTargets then lib.concatStringsSep ";" supportedTargets else "gfx1200";
  sourceRoot = "aotriton";
  suffix = if !anySupportedTargets then "-shim" else "${clr.gpuArchSuffix}";

  flydsl-llvm = callPackage ./flydsl-llvm.nix { inherit python3; };
  flydsl = python3.pkgs.callPackage ./flydsl { inherit clr flydsl-llvm; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "aotriton${suffix}";
  version = "0.15b";
  inherit sourceRoot;

  srcs = [
    (fetchFromGitHub {
      owner = "ROCm";
      repo = "aotriton";
      tag = finalAttrs.version;
      hash = "sha256-ekc1ROs+gLOxlUU0+lK2mVTD3B8HkYb9nZrixi5f8p4=";
      # for reference false is the default, setting it here to document upstream has an unused triton submodule that is ~500MB we don't want to download.
      fetchSubmodules = false;
      name = sourceRoot;
    })
    (fetchFromGitHub {
      owner = "ROCm";
      repo = "aiter";
      # See third_party/aiter.txt
      tag = "v0.1.22";
      hash = "sha256-jR0RWJSkHV9i0UIad4GVk+XoeU4EqAtQfj11Jh5gLgU=";
      name = "aiter";
    })
  ];

  patches = [
    ./aiter-no-git-checkout.patch
    ./pip.patch
    ./use-response-file.patch
  ];

  cmakeBuildType = "RelWithDebInfo";
  separateDebugInfo = true;
  __structuredAttrs = true;
  strictDeps = true;
  # Only set big-parallel when we are building kernels, no-image mode build is faster
  requiredSystemFeatures = if anySupportedTargets then [ "big-parallel" ] else [ ];

  env = {
    AOTRITON_CI_SUPPLIED_SHA1 = finalAttrs.version;
    ROCM_PATH = "${clr}";
    CFLAGS = "-w -g1 -gz -Wno-c++11-narrowing";
    CXXFLAGS = finalAttrs.env.CFLAGS;
    TRITON_STORE_BINARY_ONLY = 1; # reduce triton disk space usage
    AOTRITON_GIT_TREESHA1 = "162eacc0555cea7afd748764d51d474b84797f61"; # git rev-parse 'HEAD^{tree}'
    TRITON_DEFAULT_FP_FUSION = "1"; # Silence warning introduced in triton 3.9 https://github.com/triton-lang/triton/pull/12479
  };

  nativeBuildInputs = [
    cmake
    # find_package(Git REQUIRED) runs even though AOTRITON_FLYDSL_KERNEL_ROOT skips the clone
    gitMinimal
    rocm-cmake
    pkg-config
    python3
    ninja
    clr
    writableTmpDirAsHomeHook # venv wants to cache in ~
  ];

  buildInputs = [
    clr
    xz
  ]
  ++ (with python3.pkgs; [
    wheel
    packaging
    pyyaml
    numpy
    filelock
    iniconfig
    pluggy
    pybind11
    pandas
    pip
    triton
    virtualenv
  ]);

  # Excerpt from README:
  # Note: do not run ninja separately, due to the limit of the current build system,
  # ninja install will run the whole build process unconditionally.
  dontBuild = true;
  # This builds+installs
  installPhase = ''
    runHook preInstall
    ninja install -j$NIX_BUILD_CORES
    runHook postInstall
  '';
  # tests are intended to be ran manually as test/ python scripts and need accelerator
  doCheck = false;
  doInstallCheck = false;

  # Need to set absolute paths to VENV and its PYTHON or
  # build fails with "AOTRITON_INHERIT_SYSTEM_SITE_TRITON is enabled
  # but triton is not available … no such file or directory"
  # Set via a preConfigure hook so a valid absolute path can be
  # picked if nix-shell is used against this package
  preConfigure = ''
    cmakeFlagsArray+=(
      "-DVENV_DIR=$(pwd)/build/venv/"
      "-DVENV_BIN_PYTHON=$(pwd)/build/venv/bin/python"
    )
  ''
  # The kernel generator looks for AITER's prebuilt .co files under <build>/v3src/aiter,
  # where upstream would `git clone` it
  + lib.optionalString anySupportedTargets ''
    mkdir -p build/v3src
    ln -s $NIX_BUILD_TOP/aiter build/v3src/aiter
  ''
  # Upstream builds this wheel against the LLVM pinned in third_party/flydsl-llvm.txt
  + lib.optionalString anySupportedTargets ''
    cmakeFlagsArray+=(
      "-DAOTRITON_USE_LOCAL_FLYDSL_WHEEL=$(echo ${flydsl.dist}/*.whl)"
    )
  '';

  cmakeFlags = [
    # Disable building kernels if no supported targets are enabled
    (lib.cmakeBool "AOTRITON_NOIMAGE_MODE" (!anySupportedTargets))
    # Use preinstalled triton from our python's site-packages
    (lib.cmakeBool "AOTRITON_INHERIT_SYSTEM_SITE_TRITON" true)
    # Circular dependency
    (lib.cmakeBool "AOTRITON_USE_TORCH" false)
    # FP32 kernels are optional, turn them off to speed up builds and save space
    # Perf sensitive code should be using BF16 or F16
    (lib.cmakeBool "AOTRITON_ENABLE_FP32_INPUTS" false)
    # Avoid kernels being skipped if build host is overloaded
    (lib.cmakeFeature "AOTRITON_GPU_BUILD_TIMEOUT" "0")
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    # Note: build will warn "AMDGPU_TARGETS was not set, and system GPU detection was unsuccsesful."
    # but this can safely be ignored, aotriton uses a different approach to pass targets
    (lib.cmakeFeature "AOTRITON_TARGET_ARCH" supportedTargets')
    # FlyDSL kernel sources (third_party/flydsl-kernel.txt), same commit as the compiler
    (lib.cmakeFeature "AOTRITON_FLYDSL_KERNEL_ROOT" "${flydsl.src}")
  ];

  passthru.flydsl = flydsl;
  passthru.flydsl-llvm = flydsl-llvm;

  passthru.tests = {
    # regression test that aotriton so doesn't crash in static constructor
    # currently known to fail on rocm toolchain but fine with default stdenv
    ld-preload-into-hello = stdenv.mkDerivation {
      name = "aotriton-basic-load-test";
      nativeBuildInputs = [ hello ];
      buildCommand = ''
        set -e
        LD_PRELOAD=${
          aotriton.override {
            gpuTargets = [ ];
          }
        }/lib/libaotriton_v2.so ${hello}/bin/hello > /dev/null
        echo "ld-preload-into-hello" > $out
      '';
    };
  };

  meta = {
    description = "ROCm Ahead of Time (AOT) Triton Math Library";
    homepage = "https://github.com/ROCm/aotriton";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
    # ld: error: unable to insert .comment after .comment
    broken = stdenv.cc.isClang;
  };
})
