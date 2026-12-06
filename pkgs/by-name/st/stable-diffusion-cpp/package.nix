{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  python3,
  autoAddDriverRunpath,
  fetchPnpmDeps,
  nodejs,
  pnpm_10,
  pnpmConfigHook,

  config ? { },

  cudaSupport ? (config.cudaSupport or false),
  cudaPackages ? { },

  rocmSupport ? (config.rocmSupport or false),
  rocmPackages ? { },
  rocmGpuTargets ? (rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets or [ ]),

  openclSupport ? false,
  clblast,
  vulkanSupport ? false,
  shaderc,
  vulkan-headers,
  vulkan-loader,
  spirv-headers,
  spirv-tools,

  metalSupport ? stdenv.hostPlatform.isDarwin,
  darwin,
  apple-sdk,

  gitUpdater,
}:

let
  inherit (lib)
    cmakeBool
    cmakeFeature
    optionals
    ;

  effectiveStdenv = if cudaSupport then cudaPackages.backendStdenv else stdenv;
in
effectiveStdenv.mkDerivation (finalAttrs: {
  pname = "stable-diffusion-cpp";
  version = "1141-e637c7b";

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "leejet";
    repo = "stable-diffusion.cpp";
    tag = "master-${finalAttrs.version}";
    hash = "sha256-sOX5MOl7XvVL+PYuSM97azKtfZkthPJNuYQdt5nm72o=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    nodejs
    pnpm_10
    pnpmConfigHook
  ]
  ++ optionals cudaSupport [
    (cudaPackages.cuda_nvcc)
    autoAddDriverRunpath
  ]
  ++ optionals vulkanSupport [
    shaderc
  ];

  buildInputs =
    (optionals cudaSupport (
      with cudaPackages;
      [
        cccl
        cuda_cudart
        libcublas
      ]
    ))
    ++ (optionals rocmSupport (
      with rocmPackages;
      [
        clr
        hipblas
        rocblas
      ]
    ))
    ++ (optionals vulkanSupport [
      spirv-headers
      vulkan-headers
      vulkan-loader
      spirv-tools
    ])
    ++ (optionals openclSupport [
      clblast
    ])
    ++ (optionals metalSupport [
      apple-sdk
    ]);

  pnpmRoot = "../examples/server/frontend";
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) src;
    pname = "stable-diffusion-cpp-webui";
    version = finalAttrs.version;
    sourceRoot = "${finalAttrs.src.name}/examples/server/frontend";
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = "sha256-g+KYypXv8sg3PXI3WI8FhY5bOxd4tb7gD35vWRbmXNc=";
  };

  cmakeFlags = [
    (cmakeBool "SD_BUILD_EXAMPLES" true)
    (cmakeBool "SD_SERVER_BUILD_FRONTEND" true)
    (cmakeBool "SD_BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    (cmakeBool "SD_USE_SYSTEM_GGML" false)
    (cmakeBool "SD_CUDA" cudaSupport)
    (cmakeBool "SD_HIPBLAS" rocmSupport)
    (cmakeBool "SD_VULKAN" vulkanSupport)
    (cmakeBool "SD_OPENCL" openclSupport)
    (cmakeBool "SD_METAL" metalSupport)
    (cmakeBool "SD_FAST_SOFTMAX" false)
  ]
  ++ optionals cudaSupport [
    (cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaPackages.flags.cmakeCudaArchitecturesString)
  ]
  ++ optionals rocmSupport [
    (cmakeFeature "CMAKE_HIP_COMPILER" "${rocmPackages.clr.hipClangPath}/clang++")
    (cmakeFeature "CMAKE_HIP_ARCHITECTURES" (builtins.concatStringsSep ";" rocmGpuTargets))
  ];

  passthru.updateScript = gitUpdater {
    rev-prefix = "master-";
    ignoredVersions = "^[0-9a-f]+$";
  };

  meta = {
    description = "Stable Diffusion inference in pure C/C++";
    homepage = "https://github.com/leejet/stable-diffusion.cpp";
    changelog = "https://github.com/leejet/stable-diffusion.cpp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "sd";
    maintainers = with lib.maintainers; [
      adriangl
      jk
    ];
    platforms = lib.platforms.unix;
    badPlatforms = lib.optionals (cudaSupport || openclSupport) lib.platforms.darwin;
    broken = metalSupport && !stdenv.hostPlatform.isDarwin;
  };
})
