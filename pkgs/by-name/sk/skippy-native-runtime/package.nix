{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  autoAddDriverRunpath,
  bashInteractive,
  cmake,
  ninja,
  pkg-config,
  gitMinimal,
  patchelf,
  python3,
  shaderc,
  nixosTests,
  spirv-headers,
  vulkan-headers,
  vulkan-loader,

  config,
  cudaSupport ? config.cudaSupport && !vulkanSupport,
  cudaPackages,
  # NCCL for multi-GPU hosts; nixpkgs' NCCL doesn't support Jetsons before Thor.
  ncclSupport ? cudaSupport && cudaPackages.nccl.meta.available,
  rocmSupport ? config.rocmSupport && !vulkanSupport,
  rocmPackages,
  rocmGpuTargets ? rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets,
  vulkanSupport ? false,
  metalSupport ? stdenv.hostPlatform.isDarwin && !cudaSupport && !rocmSupport && !vulkanSupport,
}:

# nixpkgs-update: no auto update
# mesh-llm's update script updates the release.
assert lib.assertMsg (
  lib.count lib.id [
    cudaSupport
    rocmSupport
    vulkanSupport
    metalSupport
  ] <= 1
) "skippy-native-runtime: at most one GPU backend may be enabled";
let
  # The Skippy release mesh-llm pins; mesh-llm's update script refreshes these hashes.
  release = {
    version = "0.80.13";
    hash = "sha256-fjLiQ3Mnzxx3HggT2ZSpPdaflYZ5XmeEZ1B/lyvWgNo=";
    # The bNNNNN tag of the llama.cpp commit this release pins.
    llamaCppHash = "sha256-hc4/BYzHJoWlbvrwUUKCQKZIP7dcDVtw0CPzEg/oloU=";
    llamaCppBuild = "12843";
    # The whisper.cpp commit this release pins, built into libllama for speech recognition.
    whisperCppRev = "231638a0717b7822784297e5980965ffcec05810";
    whisperCppHash = "sha256-9d0VAIgRkBkcinBQGSDdfK3ShBiFbziZrgEYYhtnRGs=";
  };

  inherit (lib) cmakeBool cmakeFeature optionals;

  # Consistently use backendStdenv with CUDA, as llama-cpp does.
  effectiveStdenv = if cudaSupport then cudaPackages.backendStdenv else stdenv;

  # One runtime per backend, as upstream ships them; each includes the CPU backend.
  backend =
    if cudaSupport then
      "cuda"
    else if rocmSupport then
      "rocm"
    else if vulkanSupport then
      "vulkan"
    else if metalSupport then
      "metal"
    else
      "cpu";

  # The backend that MeshLLM's GPU benchmark tool links against.
  gpuBackendLib =
    {
      cuda = "libggml-cuda.so";
      rocm = "libggml-hip.so";
    }
    .${backend} or null;
in
effectiveStdenv.mkDerivation (finalAttrs: {
  pname = "skippy-native-runtime";
  inherit (release) version;

  __structuredAttrs = true;
  strictDeps = true;

  # Upstream llama.cpp at the release Skippy pins, plus its patch queue.
  src = fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    tag = "b${release.llamaCppBuild}";
    hash = release.llamaCppHash;
  };

  patches = [
    # GGML_CPU_ALL_VARIANTS adds two armv9.2 variants built with +sme, which
    # GCC 13 rejects: cudaPackages_12_6, the CUDA of JetPack 6, uses it as host
    # compiler. Probe each variant's -march and skip the unsupported ones; from
    # https://github.com/ggml-org/llama.cpp/pull/26103.
    (fetchpatch2 {
      name = "ggml-cpu-skip-unsupported-arm-variants.patch";
      url = "https://github.com/ggml-org/llama.cpp/commit/22d23a9c425e083d7a8d2dc8358163f6e1843c5c.patch?full_index=1";
      hash = "sha256-vA1fCMeiEreNcuFxhQhs+nWNvKQspFRqbzyga4DROG8=";
    })
    (fetchpatch2 {
      name = "ggml-cpu-probe-c-compiler-for-arm-variants.patch";
      url = "https://github.com/ggml-org/llama.cpp/commit/c0c2fab263d14c0db4c71d325ab1002489f14fb6.patch?full_index=1";
      hash = "sha256-I1ZTMNkgK8qEmRs1R78xikUq9qbLyQ9pUTURGfznUtc=";
    })
  ];

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    gitMinimal
    ninja
    patchelf
    pkg-config
    python3
  ]
  ++ optionals cudaSupport [
    cudaPackages.cuda_nvcc
    autoAddDriverRunpath
  ]
  # glslc compiles the Vulkan shaders at build time.
  ++ optionals vulkanSupport [ shaderc ];

  buildInputs =
    optionals cudaSupport (
      with cudaPackages;
      [
        cccl
        cuda_cudart
        libcublas
      ]
      ++ optionals ncclSupport [ nccl ]
    )
    ++ optionals rocmSupport (
      with rocmPackages;
      [
        clr
        hipblas
        rocblas
      ]
    )
    ++ optionals vulkanSupport [
      spirv-headers
      vulkan-headers
      vulkan-loader
    ];

  postPatch = ''
    # Apply the patch queue as upstream's scripts/prepare-llama.sh does
    # (core, model_support, generated; `git am --3way`).
    llamaDir=${finalAttrs.passthru.skippySrc}/llama_cpp
    patchDir=$llamaDir/patches
    queue=("$patchDir"/*.patch)
    for set in model_support generated; do
      if [ -f "$patchDir/$set/series" ]; then
        while IFS= read -r p || [ -n "$p" ]; do queue+=("$patchDir/$set/''${p%$'\r'}"); done < "$patchDir/$set/series"
      fi
    done
    git init -q
    git add -A
    # No automatic gc: it would run in the background while `rm -rf .git` runs.
    gitArgs=(-c user.name=nixbld -c user.email=nixbld@localhost -c core.hooksPath=/dev/null -c gc.auto=0)
    git "''${gitArgs[@]}" commit -q --no-gpg-sign -m base
    git "''${gitArgs[@]}" am -q --3way --no-gpg-sign "''${queue[@]}"
    rm -rf .git

    # llama.cpp reports the commit it was built from; the tarball doesn't carry it.
    appendToVar cmakeFlags "-DLLAMA_BUILD_COMMIT=$(head -c 7 $llamaDir/upstream.txt)"
  '';

  cmakeFlags = [
    (cmakeBool "GGML_NATIVE" false) # -march=native would make builds non-deterministic
    (cmakeBool "BUILD_SHARED_LIBS" true)
    # Only the libraries mesh-llm loads, including the multimodal one.
    (cmakeBool "LLAMA_BUILD_TOOLS" false)
    (cmakeBool "LLAMA_BUILD_SERVER" false)
    (cmakeBool "LLAMA_BUILD_APP" false)
    (cmakeBool "LLAMA_BUILD_EXAMPLES" false)
    (cmakeBool "LLAMA_BUILD_TESTS" false)
    (cmakeBool "LLAMA_BUILD_MTMD" true)
    (cmakeBool "MTMD_VIDEO" false)
    (cmakeBool "LLAMA_OPENSSL" false)
    (cmakeFeature "LLAMA_BUILD_NUMBER" finalAttrs.passthru.llamaCppBuild)
    (cmakeBool "GGML_CUDA" cudaSupport)
    (cmakeBool "GGML_HIP" rocmSupport)
    (cmakeBool "GGML_METAL" metalSupport)
    (cmakeBool "GGML_VULKAN" vulkanSupport)
    # All CPU variants as loadable backends; ggml picks one at runtime, from
    # here rather than next to the executable that loads them.
    (cmakeBool "GGML_CPU_ALL_VARIANTS" true)
    (cmakeBool "GGML_BACKEND_DL" true)
    (cmakeFeature "GGML_BACKEND_DIR" "${placeholder "out"}/lib/ggml-backends")
    # Speech recognition, on by default in upstream's builds (build-llama.sh).
    (cmakeFeature "SKIPPY_WHISPER_SOURCE_DIR" "${finalAttrs.passthru.whisperCppSrc}")
  ]
  ++ optionals cudaSupport [
    (cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaPackages.flags.cmakeCudaArchitecturesString)
    # As upstream's build-llama.sh; GGML_CUDA_DISABLE_GRAPHS=1 turns them off at run time.
    (cmakeBool "GGML_CUDA_GRAPHS" true)
    (cmakeBool "GGML_CUDA_NCCL" ncclSupport)
  ]
  ++ optionals rocmSupport [
    (cmakeFeature "CMAKE_HIP_COMPILER" "${rocmPackages.clr.hipClangPath}/clang++")
    (cmakeFeature "CMAKE_HIP_ARCHITECTURES" (lib.concatStringsSep ";" rocmGpuTargets))
  ]
  # The same Metal flags as nixpkgs' llama-cpp.
  ++ optionals metalSupport [
    (cmakeFeature "CMAKE_C_FLAGS" "-D__ARM_FEATURE_DOTPROD=1")
    (cmakeBool "GGML_METAL_EMBED_LIBRARY" true)
  ];

  # Package with upstream's script, so the manifest stays upstream's format. It runs
  # last, after the postFixupHooks that patch runpaths, because mesh-llm checksums
  # every bundled file. --keep-runpath keeps the store paths after $ORIGIN;
  # --no-model-package-tool skips skippy-package-builder, an offline publishing tool
  # mesh-llm doesn't call.
  preFixup = ''
    packageNativeRuntime() {
      cp -r ${finalAttrs.passthru.skippySrc} skippy && chmod -R u+w skippy
      ${lib.optionalString (gpuBackendLib != null) ''
        # The GPU benchmark tool links with the runpath of the backend it measures
        # (driver libraries included); --keep-runpath keeps it after $ORIGIN.
        NIX_LDFLAGS+=" -rpath $(patchelf --print-rpath $out/lib/ggml-backends/${gpuBackendLib})"
      ''}
      ${lib.optionalString cudaSupport ''
        # Upstream's CUDA bundles carry libcudart and its license for that tool.
        export CUDA_LIBRARY_PATH=${cudaPackages.cuda_cudart}/lib
        export SKIPPY_CUDA_LICENSE_FILE=${cudaPackages.cuda_cudart}/LICENSE
        # The tool's GPU architectures, as the backend's.
        export LLAMA_STAGE_CUDA_ARCHITECTURES="${cudaPackages.flags.cmakeCudaArchitecturesString}"
      ''}
      ${lib.optionalString rocmSupport ''
        # The GPU benchmark tool, built with hipcc for the same GPUs as the backend.
        export HIPCC=${rocmPackages.clr}/bin/hipcc
        export LLAMA_STAGE_AMDGPU_TARGETS="${lib.concatStringsSep ";" rocmGpuTargets}"
      ''}
      # The top rank: mesh-llm prefers this bundle over upstream's downloads.
      export SKIPPY_NATIVE_RUNTIME_RANK=1000
      # Only the unpacked bundle, without upstream's release archive.
      export SKIPPY_NATIVE_RUNTIME_ARCHIVE=0
      mkdir core && cp -P $out/lib/lib*${effectiveStdenv.hostPlatform.extensions.sharedLibrary}* core/
      patchShebangs skippy/scripts
      # The bundle carries llama.cpp's license, read from the llama.cpp checkout.
      # The script uses compgen, which the non-interactive bash lacks.
      LLAMA_STAGE_BUILD_DIR=$PWD/core LLAMA_WORKDIR=${finalAttrs.src} \
        ${lib.getExe bashInteractive} skippy/scripts/package-native-runtime.sh --backend ${backend} \
          --keep-runpath --no-model-package-tool --out $out/share/mesh-llm/runtimes \
          --id-suffix nixpkgs
    }
    postFixupHooks+=(packageNativeRuntime)
  '';

  passthru = {
    inherit backend;
    # Environment for the programs that load this bundle.
    hostEnvironment = lib.optionalAttrs cudaSupport {
      # mesh-llm accepts a CUDA bundle only when it detects a CUDA toolkit on the
      # host (ldconfig, LD_LIBRARY_PATH, /usr/local/cuda); this bundle finds CUDA
      # through its runpath instead. The variable is upstream's documented
      # override (crates/skippy-native-runtime/README.md in Skippy).
      SKIPPY_CUDA_TOOLKIT_MAJOR = cudaPackages.cudaMajorVersion;
    };
    skippySrc = fetchFromGitHub {
      owner = "Mesh-LLM";
      repo = "skippy";
      tag = "v${finalAttrs.version}";
      inherit (release) hash;
    };
    whisperCppSrc = fetchFromGitHub {
      owner = "ggml-org";
      repo = "whisper.cpp";
      rev = release.whisperCppRev;
      hash = release.whisperCppHash;
    };
    # llama.cpp release number of src (its bNNNNN tag), reported by the library.
    inherit (release) llamaCppBuild;

    # Serves a model with mesh-llm and this runtime.
    tests = lib.optionalAttrs effectiveStdenv.hostPlatform.isLinux {
      nixos = nixosTests.mesh-llm;
    };
  };

  meta = {
    description = "Patched llama.cpp libraries that Skippy and MeshLLM load for inference (${backend} backend)";
    longDescription = ''
      The inference engine of skippy and mesh-llm, which bundle it; install
      those instead. The backend is chosen with `cudaSupport`, `rocmSupport`,
      `vulkanSupport` and `metalSupport` (the default on macOS), otherwise
      it is CPU only.
    '';
    homepage = "https://github.com/Mesh-LLM/skippy";
    changelog = "https://github.com/Mesh-LLM/skippy/releases/tag/v${finalAttrs.version}";
    # llama.cpp and whisper.cpp are MIT; Skippy's patches are MIT or Apache-2.0. CUDA bundles also
    # carry a copy of NVIDIA's libcudart.
    license =
      with lib.licenses;
      [
        mit
        asl20
      ]
      ++ optionals cudaSupport cudaPackages.cuda_cudart.meta.license;
    sourceProvenance =
      with lib.sourceTypes;
      [ fromSource ] ++ optionals cudaSupport [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ kleinbem ];
    # What upstream's scripts/package-native-runtime.sh can package.
    platforms = lib.intersectLists (lib.platforms.linux ++ lib.platforms.darwin) (
      lib.platforms.x86_64 ++ lib.platforms.aarch64
    );
    # Upstream packages only Metal and CPU runtimes for macOS; nixpkgs' ROCm
    # LLVM is x86_64-linux only.
    badPlatforms =
      optionals (cudaSupport || rocmSupport || vulkanSupport) lib.platforms.darwin
      ++ optionals rocmSupport [ "aarch64-linux" ];
    broken = metalSupport && !effectiveStdenv.hostPlatform.isDarwin;
  };
})
