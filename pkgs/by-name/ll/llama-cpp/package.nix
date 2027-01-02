{
  lib,
  buildPackages,
  autoAddDriverRunpath,
  cmake,
  ctestCheckHook,
  fetchFromGitHub,
  installShellFiles,
  runCommand,
  stdenv,

  config,
  # The SYCL build uses the oneAPI stdenv, which a CUDA build would replace.
  cudaSupport ? config.cudaSupport && !syclSupport,
  cudaPackages ? { },

  rocmSupport ? config.rocmSupport,
  rocmPackages ? { },
  rocmGpuTargets ? rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets,

  syclSupport ? false,
  intel-oneapi-toolkit,
  level-zero,

  cpuArchDynamicDispatch ? true,

  openclSupport ? false,
  clblast,

  blasSupport ? builtins.all (x: !x) [
    cudaSupport
    metalSupport
    openclSupport
    rocmSupport
    syclSupport
    vulkanSupport
  ],
  blas,

  fetchNpmDeps,
  nodejs_latest,
  npmHooks,

  pkg-config,
  python3,
  metalSupport ? stdenv.hostPlatform.isDarwin && !openclSupport,
  vulkanSupport ? false,
  rpcSupport ? false,
  openssl,
  glslang,
  shaderc,
  spirv-headers,
  spirv-tools,
  vulkan-headers,
  vulkan-loader,
  ninja,
  nixosTests,
}:

let
  # Upstream reads these from git, which the release tarball does not ship.
  # They are purely informational: `llama-server --version`, `/props`, and the web UI.
  buildNumber = "13368";
  buildCommit = "7b923e6";

  # ggml-vulkan builds shaderc from source, laid out like utils/git-sync-deps would.
  shadercSources = runCommand "llama-cpp-shaderc-sources" { } ''
    cp -r --no-preserve=mode ${shaderc.src} $out
    ln -s ${glslang.src} $out/third_party/glslang
    ln -s ${spirv-tools.src} $out/third_party/spirv-tools
    ln -s ${spirv-headers.src} $out/third_party/spirv-headers
  '';

  # It's necessary to consistently use backendStdenv when building with CUDA support,
  # otherwise we get libstdc++ errors downstream.
  # cuda imposes an upper bound on the gcc version
  effectiveStdenv =
    if cudaSupport then
      cudaPackages.backendStdenv
    # The SYCL backend needs the oneAPI DPC++ compiler.
    else if syclSupport then
      intel-oneapi-toolkit.stdenv
    else
      stdenv;
  inherit (lib)
    cmakeBool
    cmakeFeature
    optionals
    optionalString
    ;

  cudaBuildInputs = with cudaPackages; [
    cccl # <nv/target>
    cuda_nvml_dev # nvml.h

    # A temporary hack for reducing the closure size, remove once cudaPackages
    # have stopped using lndir: https://github.com/NixOS/nixpkgs/issues/271792
    cuda_cudart
    libcublas
  ];

  rocmBuildInputs = with rocmPackages; [
    clr
    hipblas
    rocblas
  ];

  vulkanBuildInputs = [
    spirv-headers
    vulkan-headers
    vulkan-loader
  ];

  buildCc = buildPackages.stdenv.cc;
in
effectiveStdenv.mkDerivation (finalAttrs: {
  pname = "llama-cpp";
  version = "1.2.0";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lXTHl74vx6vzPJnHvajH0CCKd9y0rUM7KJZzZm7UmmM=";
  };

  nativeBuildInputs = [
    cmake
    installShellFiles
    ninja
    nodejs_latest
    npmHooks.npmConfigHook
    pkg-config
  ]
  ++ optionals cudaSupport [
    cudaPackages.cuda_nvcc
    autoAddDriverRunpath
  ]
  ++ optionals vulkanSupport [
    # shaderc and its dependencies generate sources at build time
    python3
  ];

  depsBuildBuild = optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    # llama-ui-embed under tools/ui needs a host compiler
    buildCc
  ];

  buildInputs =
    optionals cudaSupport cudaBuildInputs
    ++ optionals openclSupport [ clblast ]
    ++ optionals rocmSupport rocmBuildInputs
    ++ optionals syclSupport [
      intel-oneapi-toolkit
      level-zero
    ]
    ++ optionals blasSupport [ blas ]
    ++ optionals vulkanSupport vulkanBuildInputs
    ++ [ openssl ];

  # Fortify adds __memcpy_chk references to the SYCL device code, which the GPU
  # driver cannot resolve when it compiles the kernels at runtime.
  hardeningDisable = optionals syclSupport [
    "fortify"
    "fortify3"
  ];

  npmRoot = "ui/apps/chat";
  npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";
  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    patches = finalAttrs.patches or [ ];
    preBuild = ''
      pushd ${finalAttrs.npmRoot}
    '';
    hash = finalAttrs.npmDepsHash;
  };

  preConfigure = ''
    pushd ${finalAttrs.npmRoot}
    LLAMA_BUILD_NUMBER=${buildNumber} npm run build
    popd
  '';

  cmakeFlags = [
    (cmakeBool "GGML_NATIVE" false) # -march=native would make builds non-deterministic
    (cmakeBool "LLAMA_BUILD_EXAMPLES" false)
    (cmakeBool "LLAMA_BUILD_SERVER" true)
    (cmakeBool "LLAMA_BUILD_TESTS" (finalAttrs.finalPackage.doCheck or false))
    (cmakeBool "LLAMA_TESTS_INSTALL" false)
    (cmakeBool "LLAMA_BUILD_IS_DEV" false)
    (cmakeBool "LLAMA_OPENSSL" true)
    (cmakeBool "BUILD_SHARED_LIBS" true)
    (cmakeBool "GGML_BLAS" blasSupport)
    (cmakeBool "GGML_CLBLAST" openclSupport)
    (cmakeBool "GGML_CUDA" cudaSupport)
    (cmakeBool "GGML_HIP" rocmSupport)
    (cmakeBool "GGML_METAL" metalSupport)
    (cmakeBool "GGML_RPC" rpcSupport)
    (cmakeBool "GGML_SYCL" syclSupport)
    (cmakeBool "GGML_VULKAN" vulkanSupport)
    (cmakeFeature "LLAMA_BUILD_NUMBER" buildNumber)
    (cmakeFeature "LLAMA_BUILD_COMMIT" buildCommit)
  ]
  ++ optionals cpuArchDynamicDispatch [
    # Build all CPU backend variants for runtime dynamic dispatch.
    # This avoids illegal instructions on older CPUs and gives optimal performance
    # on newer ones without needing separate builds.
    # Enabling AVX2 can make CPU inference 13x faster compared to NixOS's x86_64 defaults.
    # Note it is not a bug that the CPU variant .so files are placed in `bin/`
    # (as opposed to `lib/`) alongside the executables by upstream's `CMakeLists.txt` design:
    # * https://github.com/ggml-org/llama.cpp/blob/b46812de78f8fbcb6cf0154947e8633ebc78d9ac/ggml/src/CMakeLists.txt#L249-L252
    # * https://github.com/ggml-org/llama.cpp/blob/b46812de78f8fbcb6cf0154947e8633ebc78d9ac/ggml/src/ggml-backend-reg.cpp#L480-L486
    (cmakeBool "GGML_CPU_ALL_VARIANTS" true)
    (cmakeBool "GGML_BACKEND_DL" true)
    # Let libggml find the backends when it is loaded from another package.
    (cmakeFeature "GGML_BACKEND_DIR" "${placeholder "out"}/bin")
  ]
  ++ optionals cudaSupport [
    (cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaPackages.flags.cmakeCudaArchitecturesString)
  ]
  ++ optionals rocmSupport [
    (cmakeFeature "CMAKE_HIP_COMPILER" "${rocmPackages.clr.hipClangPath}/clang++")
    (cmakeFeature "CMAKE_HIP_ARCHITECTURES" (builtins.concatStringsSep ";" rocmGpuTargets))
  ]
  ++ optionals metalSupport [
    (cmakeFeature "CMAKE_C_FLAGS" "-D__ARM_FEATURE_DOTPROD=1")
    (cmakeBool "LLAMA_METAL_EMBED_LIBRARY" true)
  ]
  ++ optionals vulkanSupport [
    (cmakeFeature "GGML_VULKAN_SHADERC_SOURCE_DIR" shadercSources.outPath)
  ]
  ++ optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    (cmakeFeature "HOST_CXX_COMPILER" (lib.getExe' buildCc "${buildCc.targetPrefix}c++"))
  ];

  postInstall = optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd llama-server --bash <($out/bin/llama-server --completion-bash)
  '';

  doCheck = true;

  # Use CTest to skip disabled tests.
  dontUseNinjaCheck = true;

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    ctestCheckHook
    (python3.withPackages (ps: [ ps.jinja2 ]))
  ];

  preCheck =
    optionalString metalSupport ''
      export GGML_METAL_DEVICES=0
    ''
    # The SYCL backend exits on this check when there is no device.
    + optionalString syclSupport ''
      export GGML_SYCL_USE_ASYNC_MEM_OP=0
    '';

  disabledTests = [
    # Network needed.
    "test-tokenizers-ggml-vocabs"
    "test-download-model"
    "test-arg-parser"
    "test-thread-safety"
    "test-llama-context-model"
    # Tests convert_hf_to_gguf, which is not installed, and needs torch.
    "test-conversion-fp8"
    "test-kv-cache-scales"
    # fails for sycl enabled builds because it needs access to compatible hardware
    "test-mtmd-impl"
  ]
  # icpx DAZ/FTZ makes nlohmann treat 5e-324 as 0 and pass 0.0 to Python.
  ++ optionals syclSupport [
    "test-jinja-py"
  ];

  passthru.updateScript = ./update.sh;
  passthru.tests = {
    nixos = nixosTests.llama-cpp;
    modular-service = nixosTests.llama-cpp-modular;
  };

  passthru.services.default = {
    imports = [ (lib.modules.importApply ./service.nix { }) ];
    llama-cpp.package = finalAttrs.finalPackage;
  };

  meta = {
    description =
      "Inference of Meta's LLaMA model (and others) in pure C/C++"
      + optionalString cudaSupport ", with CUDA support"
      + optionalString rocmSupport ", with ROCm support"
      + optionalString syclSupport ", with SYCL support"
      + optionalString vulkanSupport ", with Vulkan support";
    homepage = "https://github.com/ggml-org/llama.cpp";
    license =
      if syclSupport then
        # Parts of the SYCL backend come from LLVM.
        lib.licenses.AND [
          lib.licenses.mit
          (lib.licenses.WITH lib.licenses.asl20 lib.licenses.llvm-exception)
        ]
      else
        lib.licenses.mit;
    mainProgram = "llama";
    maintainers = with lib.maintainers; [
      booxter
      philiptaron
      recutita
      xddxdd
      yuannan
    ];
    teams = [ lib.teams.cuda ];
    platforms =
      if syclSupport then
        lib.intersectLists lib.platforms.unix intel-oneapi-toolkit.meta.platforms
      else
        lib.platforms.unix;
    badPlatforms = optionals (cudaSupport || openclSupport) lib.platforms.darwin;
    broken =
      metalSupport && !effectiveStdenv.hostPlatform.isDarwin
      # ggml-sycl needs icpx as the C++ compiler, which the CUDA stdenv replaces.
      || cudaSupport && syclSupport;
  };
})
