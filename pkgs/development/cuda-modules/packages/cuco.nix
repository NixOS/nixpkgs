{
  _cuda,
  addDriverRunpath,
  backendStdenv,
  catch2_3,
  cmake,
  cuda_cudart,
  cuda_nvcc,
  cudaAtLeast,
  cudaMajorMinorVersion,
  cudaNamePrefix,
  fetchFromGitHub,
  flags,
  lib,
  ninja,
  rapids-cmake,
  unstableGitUpdater,
}:
let
  source =
    if cudaMajorMinorVersion == "13.5" then
      {
        version = "0-unstable-2026-09-17";
        rev = "8ed532dc0ba3ba664d1d41027269908ddcde04c8";
        hash = "sha256-gzy73Ai9uWXVpCuR46hsYVty6JFD0lM+z1b4i3a2HNU=";
      }
    else
      {
        version = "0-unstable-2026-07-02";
        rev = "0883368d39296f3bef3a058033141bcc642c5c54";
        hash = "sha256-fK7jpF4V5djX/drGabq8YePVm0AevM8W0jvPFtXXKZQ=";
      };
in
backendStdenv.mkDerivation (finalAttrs: {
  name = "${cudaNamePrefix}-${finalAttrs.pname}-${finalAttrs.version}";
  pname = "cuco";
  inherit (source) version;

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "cuCollections";
    inherit (source) rev hash;
  };

  nativeBuildInputs = [
    cmake
    ninja
    cuda_nvcc
    rapids-cmake
  ];

  buildInputs = [
    cuda_cudart
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail \
        "\''${CMAKE_CURRENT_BINARY_DIR}/CUCO_RAPIDS.cmake" \
        "${rapids-cmake}/share/rapids-cmake/RAPIDS.cmake"
  '';

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" flags.cmakeCudaArchitecturesString)
    (lib.cmakeBool "INSTALL_CUCO" true)
    (lib.cmakeBool "BUILD_BENCHMARKS" false)
    (lib.cmakeBool "BUILD_EXAMPLES" false)
    (lib.cmakeBool "BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeFeature "CPM_Catch2_SOURCE" catch2_3.src.outPath)
    (lib.cmakeBool "CUCO_DOWNLOAD_ROARING_TESTDATA" false)
  ];

  doCheck = false; # needs gpu

  # stolen from cutlass
  # NOTE: Because the test cases immediately create and try to run the binaries, we don't have an opportunity
  # to patch them with autoAddDriverRunpath. To get around this, we add the driver runpath to the environment.
  # TODO: This would break Jetson when using cuda_compat, as it must come first.
  preCheck = lib.optionalString finalAttrs.finalPackage.doCheck ''
    export LD_LIBRARY_PATH="$(readlink -mnv "${addDriverRunpath.driverLink}/lib")"
  '';

  passthru = {
    gpuCheck = finalAttrs.finalPackage.overrideAttrs {
      requiredSystemFeatures = [
        "big-parallel"
        "cuda"
      ];
      doCheck = true;
      enableParallelChecking = false; # 500+ tests
    };

    updateScript = unstableGitUpdater { branch = "dev"; };
    platformAssertions = [
      {
        message = "cuCollections requires CCCL 3.4.3, first shipped with CUDA 13.4 (found ${cudaMajorMinorVersion})";
        assertion = cudaAtLeast "13.4";
      }
      # https://github.com/NVIDIA/cuCollections#requirements
      {
        message = "cuCollections supports CUDA compute capabilities 7.0 and newer (found ${builtins.toJSON backendStdenv.cudaCapabilities})";
        assertion = lib.all (lib.flip lib.versionAtLeast "7.0") backendStdenv.cudaCapabilities;
      }
    ];
  };

  meta = {
    description = "Header-only library of GPU-accelerated, concurrent data structures";
    homepage = "https://github.com/NVIDIA/cuCollections";
    license = lib.licenses.asl20;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    badPlatforms = _cuda.lib._mkMetaBadPlatforms finalAttrs;
    maintainers = with lib.maintainers; [ ethancedwards8 ];
    teams = [ lib.teams.cuda ];
  };
})
