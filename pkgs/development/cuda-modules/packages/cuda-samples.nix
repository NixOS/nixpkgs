{
  autoAddDriverRunpath,
  backendStdenv,
  _cuda,
  cmake,
  cccl,
  cuda_culibos,
  cuda_cudart,
  cuda_nvcc,
  cuda_nvrtc,
  cuda_tileiras,
  nvtx,
  cuda_profiler_api,
  cudaAtLeast,
  cudaNamePrefix,
  cudaOlder,
  dlpack,
  fetchFromGitHub,
  flags,
  lib,
  libcublas,
  libcudla,
  libcufft,
  libcurand,
  libcusolver,
  libcusparse,
  libnpp,
  libnvjitlink,
  libnvjpeg,
}:
let
  samplesDir = if cudaAtLeast "13.5" then "cpp" else "Samples";
in
backendStdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  name = "${cudaNamePrefix}-${finalAttrs.pname}-${finalAttrs.version}";
  pname = "cuda-samples";
  version =
    if cudaAtLeast "13.5" then
      "13.5"
    else if cudaAtLeast "13" then
      "13.0"
    else
      "12.8";

  # We should be able to use samples from the latest version of CUDA
  # on most of the CUDA package sets we have.
  # Plus, 12.8 and later are rewritten to use CMake which makes it much, much easier to build.
  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "cuda-samples";
    tag = "v${finalAttrs.version}";
    hash = lib.getAttr finalAttrs.version {
      "13.5" = "sha256-sGIYZKNqfsEkrqxvAyV6M7ukLKT7I2pzkTgX05UoQVM=";
      "13.0" = "sha256-bOcAE/OzOI6MWTh+bFZfq1en6Yawu+HI8W+xK+XaCqg=";
      "12.8" = "sha256-Ba0Fi0v/sQ+1iJ4mslgyIAE+oK5KO0lMoTQCC91vpiA=";
    };
  };

  prePatch =
    let
      samplesAtLeast = lib.versionAtLeast finalAttrs.version;
      samplesOlder = lib.versionOlder finalAttrs.version;
    in
    # https://github.com/NVIDIA/cuda-samples/issues/333
    lib.optionalString (samplesOlder "13.5") ''
      nixLog "removing sample 0_Introduction/UnifiedMemoryStreams which requires OpenMP support for CUDA"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/0_Introduction/CMakeLists.txt" \
        --replace-fail \
          'add_subdirectory(UnifiedMemoryStreams)' \
          '# add_subdirectory(UnifiedMemoryStreams)'
    ''
    # This sample tries to use a relative path, which doesn't work for our splayed installation.
    + lib.optionalString (samplesOlder "13") ''
      nixLog "patching sample 0_Introduction/matrixMul_nvrtc"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/0_Introduction/matrixMul_nvrtc/CMakeLists.txt" \
        --replace-fail \
          "\''${CUDAToolkit_BIN_DIR}/../include/cooperative_groups" \
          "${lib.getOutput "include" cuda_cudart}/include/cooperative_groups" \
        --replace-fail \
          "\''${CUDAToolkit_BIN_DIR}/../include/nv" \
          "${lib.getOutput "include" cccl}/include/nv" \
        --replace-fail \
          "\''${CUDAToolkit_BIN_DIR}/../include/cuda" \
          "${lib.getOutput "include" cccl}/include/cuda"
    ''
    + lib.optionalString (samplesAtLeast "13" && samplesOlder "13.5") ''
      nixLog "patching sample 0_Introduction/matrixMul_nvrtc"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/0_Introduction/matrixMul_nvrtc/CMakeLists.txt" \
        --replace-fail \
          "\''${CUDA_INCLUDE_DIR}/cooperative_groups" \
          "${lib.getOutput "include" cuda_cudart}/include/cooperative_groups" \
        --replace-fail \
          "\''${CUDA_INCLUDE_DIR}/cccl/nv" \
          "${lib.getOutput "include" cccl}/include/nv" \
        --replace-fail \
          "\''${CUDA_INCLUDE_DIR}/cccl/cuda" \
          "${lib.getOutput "include" cccl}/include/cuda"
    ''
    # These three samples give undefined references, like
    # nvlink error   : Undefined reference to '__cudaCDP2Free' in 'CMakeFiles/cdpBezierTessellation.dir/BezierLineCDP.cu.o'
    # nvlink error   : Undefined reference to '__cudaCDP2Malloc' in 'CMakeFiles/cdpBezierTessellation.dir/BezierLineCDP.cu.o'
    # nvlink error   : Undefined reference to '__cudaCDP2GetParameterBufferV2' in 'CMakeFiles/cdpBezierTessellation.dir/BezierLineCDP.cu.o'
    # nvlink error   : Undefined reference to '__cudaCDP2LaunchDeviceV2' in 'CMakeFiles/cdpBezierTessellation.dir/BezierLineCDP.cu.o'
    + ''
      for sample in cdp{AdvancedQuicksort,BezierTessellation,Quadtree,SimplePrint,SimpleQuicksort}; do
        nixLog "removing sample 3_CUDA_Features/$sample which fails to link"
        substituteInPlace \
          "$NIX_BUILD_TOP/$sourceRoot/${samplesDir}/3_CUDA_Features/CMakeLists.txt" \
          --replace-fail \
            "add_subdirectory($sample)" \
            "# add_subdirectory($sample)"
      done
      unset -v sample
    ''
    + lib.optionalString (cudaOlder "12.4") ''
      nixLog "removing sample 3_CUDA_Features/graphConditionalNodes which requires at least CUDA 12.4"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/3_CUDA_Features/CMakeLists.txt" \
        --replace-fail \
          "add_subdirectory(graphConditionalNodes)" \
          "# add_subdirectory(graphConditionalNodes)"
    ''
    # For some reason this sample requires a static library, which we don't propagate by default due to size.
    + lib.optionalString (samplesOlder "13.5") ''
      nixLog "patching sample 4_CUDA_Libraries/simpleCUFFT_callback to use dynamic library"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/4_CUDA_Libraries/simpleCUFFT_callback/CMakeLists.txt" \
        --replace-fail \
          'CUDA::cufft_static' \
          'CUDA::cufft'
    ''
    # Patch to use the correct path to libnvJitLink.so, or disable the sample if older than 12.4.
    + lib.optionalString (cudaOlder "12.4") ''
      nixLog "removing sample 4_CUDA_Libraries/jitLto which requires at least CUDA 12.4"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/4_CUDA_Libraries/CMakeLists.txt" \
        --replace-fail \
          "add_subdirectory(jitLto)" \
          "# add_subdirectory(jitLto)"
    ''
    + lib.optionalString (samplesOlder "13") ''
      nixLog "patching sample 4_CUDA_Libraries/jitLto to use correct path to libnvJitLink.so"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/4_CUDA_Libraries/jitLto/CMakeLists.txt" \
        --replace-fail \
          "\''${CUDAToolkit_LIBRARY_DIR}/libnvJitLink.so" \
          "${lib.getLib libnvjitlink}/lib/libnvJitLink.so"
    ''
    # /build/NVIDIA-cuda-samples-v12.8/Samples/4_CUDA_Libraries/watershedSegmentationNPP/watershedSegmentationNPP.cpp:272:80: error: cannot convert 'size_t*' {aka 'long unsigned int*'} to 'int*'
    #   272 |         nppStatus = nppiSegmentWatershedGetBufferSize_8u_C1R(oSizeROI[nImage], &aSegmentationScratchBufferSize[nImage]);
    #       |                                                                                ^~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    #       |                                                                                |
    #       |                                                                                size_t* {aka long unsigned int*}
    + lib.optionalString (cudaOlder "12.8") ''
      nixLog "removing sample 4_CUDA_Libraries/watershedSegmentationNPP which requires at least CUDA 12.8"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/Samples/4_CUDA_Libraries/CMakeLists.txt" \
        --replace-fail \
          "add_subdirectory(watershedSegmentationNPP)" \
          "# add_subdirectory(watershedSegmentationNPP)"
    ''
    # NVVM samples require a specific build of LLVM, which is a hassle.
    + ''
      nixLog "removing samples 7_libNVVM which require a specific build of LLVM"
      substituteInPlace \
        "$NIX_BUILD_TOP/$sourceRoot/${samplesDir}/CMakeLists.txt" \
        --replace-fail \
          'add_subdirectory(7_libNVVM)' \
          '# add_subdirectory(7_libNVVM)'
    ''
    # Don't use hard-coded CUDA architectures
    + lib.optionalString (samplesOlder "13.5") ''
      nixLog "patching CMakeLists.txt to use provided CUDA architectures"
      local path=""
      while IFS= read -r -d $'\0' path; do
        nixLog "removing CMAKE_CUDA_ARCHITECTURES declaration from $path"
        substituteInPlace \
          "$path" \
          --replace-fail \
            'set(CMAKE_CUDA_ARCHITECTURES' \
            '# set(CMAKE_CUDA_ARCHITECTURES'
      done < <(grep --files-with-matches --null "set(CMAKE_CUDA_ARCHITECTURES" --recursive "$NIX_BUILD_TOP/$sourceRoot")
      unset -v path
    ''
    + lib.optionalString (samplesAtLeast "13.5") ''
      substituteInPlace \
        cpp/4_CUDA_Libraries/randomFog/CMakeLists.txt \
        cpp/5_Domain_Specific/{simpleVulkan,simpleVulkanMMAP,vulkanImageCUDA}/CMakeLists.txt \
        --replace-fail 'file(READ "/etc/os-release" OS_RELEASE_CONTENTS)' 'set(OS_RELEASE_CONTENTS "")'

      substituteInPlace "$NIX_BUILD_TOP/$sourceRoot/cmake/DetectCudaArch.cmake" \
        --replace-fail \
          'if(_arch IN_LIST _effective_archs)' \
          'string(REGEX REPLACE "[af]$" "" _base_arch "''${_arch}")
              if(_base_arch IN_LIST _effective_archs)'
    '';

  nativeBuildInputs = [
    autoAddDriverRunpath
    cmake
    cuda_nvcc
  ]
  ++ lib.optionals (cudaAtLeast "13.5") [ cuda_tileiras ];

  buildInputs = [
    cccl
    cuda_cudart
    cuda_nvrtc
    nvtx
    cuda_profiler_api
    libcublas
    libcufft
    libcurand
  ]
  ++ lib.optionals (cudaOlder "13.5") [ libcusolver ]
  ++ [ libcusparse ]
  ++ lib.optionals (cudaOlder "13.5") [ libnpp ]
  ++ [ libnvjitlink ]
  ++ lib.optionals (cudaOlder "13.5") [ libnvjpeg ]
  ++ lib.optionals (cudaAtLeast "13.5") [ dlpack ]
  ++ lib.optionals libcudla.meta.available [ libcudla ]
  ++ lib.optionals (cudaAtLeast "13") [ cuda_culibos ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" flags.cmakeCudaArchitecturesString)
    (lib.cmakeBool "BUILD_TEGRA" backendStdenv.hasJetsonCudaCapability)
  ]
  ++ lib.optionals (cudaAtLeast "13.5") [ (lib.cmakeBool "CPM_LOCAL_PACKAGES_ONLY" true) ];

  # TODO(@connorbaker):
  # For some reason, using the combined find command doesn't delete directories:
  # find "$PWD/Samples" \
  #     \( -type d -name CMakeFiles \) \
  #     -o \( -type f -name cmake_install.cmake \) \
  #     -o \( -type f -name Makefile \) \
  #     -exec rm -rf {} +
  installPhase = ''
    runHook preInstall

    pushd "$NIX_BUILD_TOP/$sourceRoot/''${cmakeBuildDir:?}" >/dev/null

    nixLog "deleting CMake related files"

    find "$PWD/${samplesDir}" -type d -name CMakeFiles -exec rm -rf {} +
    find "$PWD/${samplesDir}" -type f -name cmake_install.cmake -exec rm -rf {} +
    find "$PWD/${samplesDir}" -type f -name Makefile -exec rm -rf {} +

    nixLog "copying $PWD/${samplesDir} to $out/"
    mkdir -p "$out"
    cp -rv "$PWD/${samplesDir}"/* "$out/"

    popd >/dev/null

    runHook postInstall
  '';

  meta = {
    description = "Samples for CUDA Developers which demonstrates features in CUDA Toolkit";
    homepage = "https://github.com/NVIDIA/cuda-samples";
    license = lib.licenses.nvidiaCuda;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = [ lib.maintainers.connorbaker ];
    teams = [ lib.teams.cuda ];
  };
})
