{
  lib,
  stdenv,
  python,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  symlinkJoin,
  autoAddDriverRunpath,

  # nativeBuildInputs
  which,
  rustPlatform,
  cargo,
  rustc,
  protobuf,
  pkg-config,
  openssl,

  # build-system
  cmake,
  grpcio-tools,
  jinja2,
  ninja,
  packaging,
  setuptools,
  setuptools-scm,
  setuptools-rust,

  # buildInputs
  elfutils,
  oniguruma,
  onednn,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  pcre2,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pcre2,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  zstd,
  numactl,
  llvmPackages,

  # dependencies
  aioprometheus,
  anthropic,
  bitsandbytes,
  blake3,
  cachetools,
  cbor2,
  compressed-tensors,
  depyf,
  einops,
  fastapi,
  grpcio,
  grpcio-reflection,
  ijson,
  importlib-metadata,
  kaldi-native-fbank,
  llguidance,
<<<<<<< HEAD
<<<<<<< HEAD
  lm-format-enforcer,
=======
<<<<<<< HEAD
  lm-format-enforcer,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  lm-format-enforcer,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  mcp,
  mistral-common,
  model-hosting-container-standards,
  msgspec,
  numba,
  numpy,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  nvidia-ml-py,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  nvidia-ml-py,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  openai,
  openai-harmony,
  opencv-python-headless,
  opentelemetry-api,
  opentelemetry-exporter-otlp,
  opentelemetry-sdk,
  opentelemetry-semantic-conventions-ai,
  outlines,
  pandas,
  partial-json-parser,
  prometheus-fastapi-instrumentator,
  psutil,
  py-cpuinfo,
  pyarrow,
  pybase64,
  pydantic,
  python-json-logger,
  python-multipart,
  pyzmq,
  ray,
  sentencepiece,
  setproctitle,
  tiktoken,
  tokenizers,
  torch,
  torchaudio,
  torchvision,
  transformers,
  uvicorn,
  xgrammar,
  # linux-only
  py-libnuma,
  # cuda-only
  cupy,
  flashinfer-cubin,
  flashinfer-jit-cache,
  flashinfer-python,
  nvidia-cudnn-frontend,
<<<<<<< HEAD
<<<<<<< HEAD
  nvidia-ml-py,
=======
<<<<<<< HEAD
  nvidia-ml-py,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nvidia-ml-py,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  quack-kernels,
  tokenspeed-mla,
  # cuda or rocm only
  xformers,
  # rocm-only
  amd-aiter,
  amd-quark,
  amdsmi,
  bash,
  datasets,
  peft,
  timm,

  # optional-dependencies
  # audio
  librosa,
  soundfile,

  # internal dependency - for overriding in overlays
  vllm-flash-attn ? null,

  cudaSupport ? torch.cudaSupport,
  cudaPackages ? { },
  rocmSupport ? torch.rocmSupport,
  rocmPackages ? { },
  gpuTargets ? [ ],
  emptyDevice ? false,
}:

let
  inherit (lib)
    lists
    strings
    trivial
    ;

  inherit (cudaPackages) flags;

  shouldUsePkg =
    pkg: if pkg != null && lib.meta.availableOn stdenv.hostPlatform pkg then pkg else null;

  # see CMakeLists.txt, grepping for CUTLASS_REVISION
  # https://github.com/vllm-project/vllm/blob/v${version}/CMakeLists.txt
  cutlass = fetchFromGitHub {
    name = "cutlass-source";
    owner = "NVIDIA";
    repo = "cutlass";
    tag = "v4.7.1";
    hash = "sha256-z/jASQGRj9fYwgyJKvzWgowG7j2zNKb3xeFUzYwwLQA=";
  };

  # FlashMLA pins its own CUTLASS version (git submodule), different from the one used by vLLM.
  # See git submodule commit at:
  # https://github.com/vllm-project/FlashMLA/tree/${flashmla.src.rev}/csrc/3rdparty
  cutlass-flashmla = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "cutlass";
    tag = "v4.3.5";
    hash = "sha256-H8jTxjv2hXO3gmxBipacSJGYr46WO96NyWQfUHjcL1E=";
  };

  # grep for DEEPGEMM_UPSTREAM_TAG in the following file
  # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/deepgemm.cmake
  deepgemm = fetchFromGitHub {
    owner = "vllm-project";
    repo = "DeepGEMM";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "82ca617e5879d0efb0aba5b91b1c81852588af6f";
    hash = "sha256-t7nv2O8f+1Ur+COG7yuimV0LG+9fMXkOy0Cj8CoL7Bs=";
=======
<<<<<<< HEAD
    rev = "82ca617e5879d0efb0aba5b91b1c81852588af6f";
    hash = "sha256-t7nv2O8f+1Ur+COG7yuimV0LG+9fMXkOy0Cj8CoL7Bs=";
=======
    rev = "44cba7d28066182852005c59052f035ebc18e211";
    hash = "sha256-vqxMwJbqNO8SZ3kKVziA/bWPZuAmAORrVY+Rgs5IF/4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "44cba7d28066182852005c59052f035ebc18e211";
    hash = "sha256-vqxMwJbqNO8SZ3kKVziA/bWPZuAmAORrVY+Rgs5IF/4=";
=======
    rev = "82ca617e5879d0efb0aba5b91b1c81852588af6f";
    hash = "sha256-t7nv2O8f+1Ur+COG7yuimV0LG+9fMXkOy0Cj8CoL7Bs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  flashmla = stdenv.mkDerivation {
    pname = "flashmla";
    # https://github.com/vllm-project/FlashMLA/blob/${src.rev}/setup.py
    version = "1.0.0";

    # grep for GIT_TAG in the following file
    # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/flashmla.cmake
    src = fetchFromGitHub {
      name = "FlashMLA-source";
      owner = "vllm-project";
      repo = "FlashMLA";
<<<<<<< HEAD
<<<<<<< HEAD
      rev = "847ef308bb7a6828c8117301f5a5a84a095a90e8";
      hash = "sha256-eFxa+J8gLz1sWi0aTJWNeoSu0Oco26Jeie2Xl+kvfcg=";
=======
<<<<<<< HEAD
      rev = "847ef308bb7a6828c8117301f5a5a84a095a90e8";
      hash = "sha256-eFxa+J8gLz1sWi0aTJWNeoSu0Oco26Jeie2Xl+kvfcg=";
=======
      rev = "b18ed7442d7da2fdc38eac11436e28acc04cb1e6";
      hash = "sha256-O+EQ9Siijkk6SXjB5G1biR8EcLQa7qNMivafe1BIT+c=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      rev = "b18ed7442d7da2fdc38eac11436e28acc04cb1e6";
      hash = "sha256-O+EQ9Siijkk6SXjB5G1biR8EcLQa7qNMivafe1BIT+c=";
=======
      rev = "847ef308bb7a6828c8117301f5a5a84a095a90e8";
      hash = "sha256-eFxa+J8gLz1sWi0aTJWNeoSu0Oco26Jeie2Xl+kvfcg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    dontConfigure = true;

    # flashmla normally relies on `git submodule update` to fetch cutlass
    buildPhase = ''
      rm -rf csrc/3rdparty/cutlass
      ln -sf ${cutlass-flashmla} csrc/3rdparty/cutlass
    '';

    installPhase = ''
      cp -rva . $out
    '';
  };

  # grep for GIT_TAG in the following file
  # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/fmha_sm100.cmake
  fmha-sm100 = fetchFromGitHub {
    owner = "vllm-project";
    repo = "MSA";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "51f4f5ce2d42783450579ed389d48b6028039192";
    hash = "sha256-m0P0T+oLzWkt/XiW2vGH1JM9i+Eig9F+muf6BUcLR20=";
=======
<<<<<<< HEAD
    rev = "51f4f5ce2d42783450579ed389d48b6028039192";
    hash = "sha256-m0P0T+oLzWkt/XiW2vGH1JM9i+Eig9F+muf6BUcLR20=";
=======
    rev = "14437868b453b3efc858878e24754cb5523e7d69";
    hash = "sha256-rXbj3qUktP2HJxxWJ7Ujw871cfMFwrgyPdEsXk3akwg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "14437868b453b3efc858878e24754cb5523e7d69";
    hash = "sha256-rXbj3qUktP2HJxxWJ7Ujw871cfMFwrgyPdEsXk3akwg=";
=======
    rev = "51f4f5ce2d42783450579ed389d48b6028039192";
    hash = "sha256-m0P0T+oLzWkt/XiW2vGH1JM9i+Eig9F+muf6BUcLR20=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  # grep for TRITON_KERNELS_TAG in the following file
  # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/triton_kernels.cmake
  triton-kernels = fetchFromGitHub {
    owner = "triton-lang";
    repo = "triton";
    tag = "v3.6.0";
    hash = "sha256-JFSpQn+WsNnh7CAPlcpOcUp0nyKXNbJEANdXqmkt4Tc=";
  };

  # grep for GIT_TAG in the following file
  # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/tml_fa4.cmake
  tml-fa4 = fetchFromGitHub {
    name = "tml-fa4-source";
    owner = "vllm-project";
    repo = "tml-fa4";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "75765e76a9c2c012c1f6ecd64577eb646eb4d303";
    hash = "sha256-zw19GAgsA0+5XzJNGLInIMN4GMRXqJsLkiVViRkv6fI=";
=======
<<<<<<< HEAD
    rev = "75765e76a9c2c012c1f6ecd64577eb646eb4d303";
    hash = "sha256-zw19GAgsA0+5XzJNGLInIMN4GMRXqJsLkiVViRkv6fI=";
=======
    rev = "2133206ae50288d266dd2b82edfc7cf0cca01006";
    hash = "sha256-zoz+m9/UEh/38U5jfN5dqk+BiEQrRQy0XiNUdoQJxDc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "2133206ae50288d266dd2b82edfc7cf0cca01006";
    hash = "sha256-zoz+m9/UEh/38U5jfN5dqk+BiEQrRQy0XiNUdoQJxDc=";
=======
    rev = "75765e76a9c2c012c1f6ecd64577eb646eb4d303";
    hash = "sha256-zw19GAgsA0+5XzJNGLInIMN4GMRXqJsLkiVViRkv6fI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # grep for GIT_TAG in the following file
  # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/flashkda.cmake
  flashkda = fetchFromGitHub {
    name = "FlashKDA-source";
    owner = "vllm-project";
    repo = "FlashKDA";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "9d9e928edc42475a67a523dd37814540d105f51c";
    hash = "sha256-B6YvcOxZYPudEK/WjC9/MelNUjI1bjPwNJmanvDB6d4=";
=======
<<<<<<< HEAD
    rev = "9d9e928edc42475a67a523dd37814540d105f51c";
    hash = "sha256-B6YvcOxZYPudEK/WjC9/MelNUjI1bjPwNJmanvDB6d4=";
=======
    rev = "a32181e2efebb75d500912a53a98b8b2a6866e03";
    hash = "sha256-08PMdM2yWMrW77wnIlfM+prWI/U87S1dv/WtubR2RKc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "a32181e2efebb75d500912a53a98b8b2a6866e03";
    hash = "sha256-08PMdM2yWMrW77wnIlfM+prWI/U87S1dv/WtubR2RKc=";
=======
    rev = "9d9e928edc42475a67a523dd37814540d105f51c";
    hash = "sha256-B6YvcOxZYPudEK/WjC9/MelNUjI1bjPwNJmanvDB6d4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  # grep for GIT_TAG in the following file
  # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/deepselect.cmake
  deepselect = fetchFromGitHub {
    name = "DeepSelect-source";
    owner = "vllm-project";
    repo = "DeepSelect";
    rev = "d96d33afe1fab0d6066da49cdc91e64c2bee65ea";
    hash = "sha256-4515RDdI1fYfeK5igyR970FjlgusbHDYxTcpcqPwQoI=";
    fetchSubmodules = true;
  };

  vllm-flash-attn' = lib.defaultTo (stdenv.mkDerivation {
    pname = "vllm-flash-attn";
    # https://github.com/vllm-project/flash-attention/blob/${src.rev}/vllm_flash_attn/__init__.py
    version = "2.7.2.post1";

    # grep for GIT_TAG in the following file
    # https://github.com/vllm-project/vllm/blob/v${version}/cmake/external_projects/vllm_flash_attn.cmake
    src = fetchFromGitHub {
      name = "flash-attention-source";
      owner = "vllm-project";
      repo = "flash-attention";
<<<<<<< HEAD
<<<<<<< HEAD
      rev = "d8dca8f06c7458a0c0e79dd9400c0446a4e77b9c";
      hash = "sha256-Zg27uUNacbyQuDdmKVgf/OgtKY95D8hW0iAik0xSG1w=";
=======
<<<<<<< HEAD
      rev = "d8dca8f06c7458a0c0e79dd9400c0446a4e77b9c";
      hash = "sha256-Zg27uUNacbyQuDdmKVgf/OgtKY95D8hW0iAik0xSG1w=";
=======
      rev = "1b32c5caf71f5183248bdeda0855d4669b1d8744";
      hash = "sha256-4vKcxED6DMN3/pPfy8kS4o6B3/Gi/VHmhaV0l0vjK+U=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      rev = "1b32c5caf71f5183248bdeda0855d4669b1d8744";
      hash = "sha256-4vKcxED6DMN3/pPfy8kS4o6B3/Gi/VHmhaV0l0vjK+U=";
=======
      rev = "d8dca8f06c7458a0c0e79dd9400c0446a4e77b9c";
      hash = "sha256-Zg27uUNacbyQuDdmKVgf/OgtKY95D8hW0iAik0xSG1w=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    patches = [
      # fix Hopper build failure
      # https://github.com/Dao-AILab/flash-attention/pull/1719
      (fetchpatch {
        url = "https://github.com/Dao-AILab/flash-attention/commit/dad67c88d4b6122c69d0bed1cebded0cded71cea.patch";
        hash = "sha256-JSgXWItOp5KRpFbTQj/cZk+Tqez+4mEz5kmH5EUeQN4=";
      })
      # fix build with newer CUTLASS
      (fetchpatch {
        url = "https://github.com/Dao-AILab/flash-attention/commit/e26dd28e487117ee3e6bc4908682f41f31e6f83a.patch";
        hash = "sha256-NkCEowXSi+tiWu74Qt+VPKKavx0H9JeteovSJKToK9A=";
      })
      # fix build with newer CUTLASS
      (fetchpatch {
        url = "https://github.com/Dao-AILab/flash-attention/commit/c75d019dea9d910312974417bc28f190dfdda6d9.patch";
        hash = "sha256-1cPuB1nF2Oi8bAkfgxx2tkeHB03ICQjn9SZ+ssnKDkI=";
      })
    ];

    # Ignore the python version check because it hard-codes minor versions and
    # is often out-of-date
    postPatch = ''
      substituteInPlace CMakeLists.txt \
        --replace-fail \
          'set(PYTHON_SUPPORTED_VERSIONS' \
          'set(PYTHON_SUPPORTED_VERSIONS "${lib.versions.majorMinor python.version}"'
    '';

    dontConfigure = true;

    # vllm-flash-attn normally relies on `git submodule update` to fetch cutlass and composable_kernel
    buildPhase = ''
      rm -rf csrc/cutlass
      ln -sf ${cutlass} csrc/cutlass
    ''
    + lib.optionalString rocmSupport ''
      rm -rf csrc/composable_kernel;
      ln -sf ${rocmPackages.composable_kernel} csrc/composable_kernel
    '';

    installPhase = ''
      cp -rva . $out
    '';
  }) vllm-flash-attn;

  cpuSupport = !cudaSupport && !rocmSupport && !emptyDevice;

  # On aarch64-linux, vLLM's CPU backend builds oneDNN with the Arm Compute Library (ACL) backend.
  # Both are pinned in cmake/cpu_extension.cmake (oneDNN v3.13 requires ACL >= 53.1).
  useAcl = cpuSupport && stdenv.hostPlatform.isAarch64 && stdenv.hostPlatform.isLinux;

  arm-compute-library-src = fetchFromGitHub {
    name = "arm-compute-library-source";
    owner = "ARM-software";
    repo = "ComputeLibrary";
    tag = "v52.6.0";
    hash = "sha256-b2PByi5o2A/Ov9+j7bRUsVCWji8oUQz4CgACVi1isBg=";
  };

  oneDnnSrc =
    if useAcl then
      fetchFromGitHub {
        name = "onednn-aarch64-source";
        owner = "uxlfoundation";
        repo = "oneDNN";
        rev = "9c5be1cc59e368aebf0909e6cf20f981ea61462a";
        hash = "sha256-1JfqHTkW03MQgujGmgGN21IgihVtM1dqlV7UZHYzY4g=";
      }
    else
      onednn.src;

  # https://github.com/pytorch/pytorch/blob/v2.9.1/torch/utils/cpp_extension.py#L2407-L2410
  supportedTorchCudaCapabilities =
    let
      real = [
        "3.5"
        "3.7"
        "5.0"
        "5.2"
        "5.3"
        "6.0"
        "6.1"
        "6.2"
        "7.0"
        "7.2"
        "7.5"
        "8.0"
        "8.6"
        "8.7"
        "8.9"
        "9.0"
        "9.0a"
        "10.0"
        "10.0a"
        "10.3"
        "10.3a"
        "11.0"
        "11.0a"
        "12.0"
        "12.0a"
        "12.1"
        "12.1a"
      ];
      ptx = lists.map (x: "${x}+PTX") real;
    in
    real ++ ptx;

  # NOTE: The lists.subtractLists function is perhaps a bit unintuitive. It subtracts the elements
  #   of the first list *from* the second list. That means:
  #   lists.subtractLists a b = b - a

  # For CUDA
  supportedCudaCapabilities = lists.intersectLists flags.cudaCapabilities supportedTorchCudaCapabilities;
  unsupportedCudaCapabilities = lists.subtractLists supportedCudaCapabilities flags.cudaCapabilities;

  isCudaJetson = cudaSupport && cudaPackages.flags.isJetsonBuild;

  # Use trivial.warnIf to print a warning if any unsupported GPU targets are specified.
  gpuArchWarner =
    supported: unsupported:
    trivial.throwIf (supported == [ ]) (
      "No supported GPU targets specified. Requested GPU targets: "
      + strings.concatStringsSep ", " unsupported
    ) supported;

  # Create the gpuTargetString.
  gpuTargetString = strings.concatStringsSep ";" (
    if gpuTargets != [ ] then
      # If gpuTargets is specified, it always takes priority.
      gpuTargets
    else if cudaSupport then
      gpuArchWarner supportedCudaCapabilities unsupportedCudaCapabilities
    else if rocmSupport then
      rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets
    else
      throw "No GPU targets specified"
  );

  mergedCudaLibraries = with cudaPackages; [
    cuda_cudart # cuda_runtime.h, -lcudart
    cccl
    libcurand # curand_kernel.h
    libcusparse # cusparse.h
    libcusolver # cusolverDn.h
    nvtx
    cuda_nvrtc
    # cusparselt # cusparseLt.h
    libcublas
  ];

  # header path ends up missing rocthrust & its deps
  rocmExtraIncludeFlags = lib.concatMapStringsSep " " (pkg: "-I${lib.getInclude pkg}/include") [
    rocmPackages.rocthrust
    rocmPackages.rocprim
    rocmPackages.hipcub
  ];

  # Some packages are not available on all platforms
  nccl = shouldUsePkg (cudaPackages.nccl or null);

  getAllOutputs = p: [
    (lib.getBin p)
    (lib.getLib p)
    (lib.getDev p)
  ];

  # Minimal CUDA toolkit for the kernels JIT-compiled at runtime (vendored DeepGEMM, FlashInfer
  # fallback, fmha_sm100), which look for $CUDA_HOME/bin/{nvcc,cuobjdump}, $CUDA_HOME/include and
  # $CUDA_HOME/lib64.
  cudaHome = symlinkJoin {
    name = "vllm-cuda-home";
    paths = lib.concatMap (p: map (o: p.${o}) (lib.remove "static" p.outputs)) (
      with cudaPackages;
      [
        cccl # include/cuda/std/*, include/cub, include/thrust (libcu++)
        cuda_crt # include/crt/host_config.h, required by nvcc
        cuda_cudart # include/cuda_runtime.h, cuda_bf16.h, cuda_fp8.h, -lcudart
        cuda_cuobjdump # bin/cuobjdump, used by DeepGEMM to check the generated SASS
        cuda_nvcc # bin/nvcc, bin/ptxas, nvvm/
      ]
    );
    # nvcc reads nvcc.profile next to its resolved binary, and the profile from cuda_nvcc only adds
    # its own include directories. Copy both and add $CUDA_HOME/include so that the JIT compilers,
    # which do not pass it themselves, find cuda_runtime.h and friends.
    postBuild = ''
      ln -s lib $out/lib64

      rm $out/bin/nvcc $out/bin/nvcc.profile
      cp ${lib.getBin cudaPackages.cuda_nvcc}/bin/nvcc $out/bin/nvcc
      cp ${lib.getBin cudaPackages.cuda_nvcc}/bin/nvcc.profile $out/bin/nvcc.profile
      chmod u+w $out/bin/nvcc.profile
      echo 'INCLUDES += "-I$(TOP)/include" $(_SPACE_)' >> $out/bin/nvcc.profile
    '';
  };

in

buildPythonPackage.override { stdenv = torch.stdenv; } (finalAttrs: {
  pname = "vllm";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.34.0";
=======
<<<<<<< HEAD
  version = "0.34.0";
=======
  version = "0.35.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.35.0";
=======
  version = "0.34.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "vllm-project";
    repo = "vllm";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-zuiF2fzeD6UBfd01PNdnCwVOVlI7GfAtDk6uAkxV+9U=";
=======
<<<<<<< HEAD
    hash = "sha256-zuiF2fzeD6UBfd01PNdnCwVOVlI7GfAtDk6uAkxV+9U=";
=======
    hash = "sha256-VtjfmB451lefQE1ujpRIjBaFFwFDhjGMXGva6jF6US0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-VtjfmB451lefQE1ujpRIjBaFFwFDhjGMXGva6jF6US0=";
=======
    hash = "sha256-zuiF2fzeD6UBfd01PNdnCwVOVlI7GfAtDk6uAkxV+9U=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoRoot = "rust";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-XCll/r1RVMbRZtb6AV3ItIE3L0ahemx0Dvzao+NbZkM=";
=======
<<<<<<< HEAD
    hash = "sha256-XCll/r1RVMbRZtb6AV3ItIE3L0ahemx0Dvzao+NbZkM=";
=======
    hash = "sha256-1jOWcegpPbyxfx9gpaK92zAITIAd9NHPAj25p5BmUf4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-1jOWcegpPbyxfx9gpaK92zAITIAd9NHPAj25p5BmUf4=";
=======
    hash = "sha256-XCll/r1RVMbRZtb6AV3ItIE3L0ahemx0Dvzao+NbZkM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    ./0002-setup.py-nix-support-respect-cmakeFlags.patch
    ./0003-propagate-pythonpath.patch
    ./0005-drop-cpu-extra-reqs.patch
    ./0006-drop-rocm-extra-reqs.patch
  ];

  postPatch =
    # Remove vendored pynvml entirely
    ''
      rm vllm/third_party/pynvml.py
      substituteInPlace tests/utils.py \
        --replace-fail \
          "from vllm.third_party.pynvml import" \
          "from pynvml import"
      substituteInPlace vllm/utils/import_utils.py \
        --replace-fail \
          "import vllm.third_party.pynvml as pynvml" \
          "import pynvml"
    ''
    # pythonRelaxDeps does not cover build-system
    + ''
      substituteInPlace pyproject.toml \
        --replace-fail "torch ==" "torch >=" \
        --replace-fail "setuptools>=77.0.3,<81.0.0" "setuptools"
    ''
    # Ignore the python version check because it hard-codes minor versions and
    # lags behind `ray`'s python interpreter support
    + ''
      substituteInPlace CMakeLists.txt \
        --replace-fail \
          'set(PYTHON_SUPPORTED_VERSIONS' \
          'set(PYTHON_SUPPORTED_VERSIONS "${lib.versions.majorMinor python.version}"'

      substituteInPlace tools/build_rust.py \
        --replace-fail 'features=["native-tls-vendored"],' ""
    '';

  nativeBuildInputs = [
    which
    rustPlatform.cargoSetupHook
    cargo
    rustc
    protobuf
    pkg-config
  ]
  ++ lib.optionals rocmSupport [
    rocmPackages.hipcc
  ]
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_nvcc
    autoAddDriverRunpath
  ]
  ++ lib.optionals isCudaJetson [
    cudaPackages.autoAddCudaCompatRunpath
  ];

  build-system = [
    cmake
    grpcio-tools
    jinja2
    ninja
    packaging
    setuptools
    setuptools-scm
    setuptools-rust
    torch
  ];

  buildInputs = [
    oniguruma
    openssl
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    pcre2
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    pcre2
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    zstd
  ]
  ++ lib.optionals cpuSupport [
    onednn
    # libgomp.so
    (lib.getLib torch.stdenv.cc.cc)
  ]
  ++ lib.optionals (cpuSupport && stdenv.hostPlatform.isLinux) [
    numactl
  ]
  ++ lib.optionals cudaSupport (
    mergedCudaLibraries
    ++ [
      elfutils
    ]
    ++ (with cudaPackages; [
      nccl
      cudnn
      libcufile
    ])
  )
  ++ lib.optionals rocmSupport (
    with rocmPackages;
    [
      clr
      rocthrust
      rocprim
      hipsparse
      hipblas
      rocrand
      hiprand
      rocblas
      miopen-hip
      hipfft
      hipcub
      hipsolver
      rocsolver
      hipblaslt
      rocm-runtime
      rccl
      rocshmem
      rocm-smi
      hipsparselt
    ]
  )
  ++ lib.optionals stdenv.cc.isClang [
    llvmPackages.openmp
  ];

  # fastapi and many other packages are pinned strictly in vllm
  pythonRelaxDeps = true;

  pythonRemoveDeps = [
    # Not packaged in nixpkgs.
    "apache-tvm-ffi" # vllm does not depend on it directly, its version is only pinned for compatibility with tilelang (also removed).
    "tilelang"
    "fastsafetensors"
    "instanttensor"

    # Cutlass DSL seems to be added only for FA4
    # which in our case handles its own deps
    "nvidia-cutlass-dsl"

    # Optional Humming kernels for quantization
    "humming-kernels"

    # Not packaged in nixpkgs. Fork of openai-harmony (which we use instead) providing the same
    # `openai_harmony` module, but with embedded tiktoken vocabularies.
    "oss-harmony"

    # CUDA-only, not packaged in nixpkgs
    "PyNvVideoCodec"
    "nvtx"

    # ROCm-only, not packaged in nixpkgs
    "mooncake-transfer-engine-rocm"
  ];
  dependencies = [
    aioprometheus
    anthropic
    bitsandbytes
    blake3
    cachetools
    cbor2
    compressed-tensors
    depyf
    einops
    fastapi
    grpcio
    grpcio-reflection
    ijson
    importlib-metadata
    kaldi-native-fbank
    llguidance
<<<<<<< HEAD
<<<<<<< HEAD
    lm-format-enforcer
=======
<<<<<<< HEAD
    lm-format-enforcer
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    lm-format-enforcer
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mcp
    mistral-common
    model-hosting-container-standards
    msgspec
    numba
    numpy
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    # Replaces the vendored pynvml (removed in postPatch), imported unconditionally
    nvidia-ml-py
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # Replaces the vendored pynvml (removed in postPatch), imported unconditionally
    nvidia-ml-py
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    openai
    openai-harmony
    opencv-python-headless
    opentelemetry-api
    opentelemetry-exporter-otlp
    opentelemetry-sdk
    opentelemetry-semantic-conventions-ai
    outlines
    pandas
    partial-json-parser
    prometheus-fastapi-instrumentator
    psutil
    py-cpuinfo
    pyarrow
    pybase64
    pydantic
    python-json-logger
    python-multipart
    pyzmq
    ray
    sentencepiece
    setproctitle
    tiktoken
    tokenizers
    torch
    # vLLM needs Torch's compiler to be present in order to use torch.compile
    torch.stdenv.cc
    torchaudio
    torchvision
    transformers
    uvicorn
    xgrammar
  ]
  ++ uvicorn.optional-dependencies.standard
  ++ aioprometheus.optional-dependencies.starlette
  ++ lib.optionals stdenv.targetPlatform.isLinux [
    py-libnuma
  ]
  ++ lib.optionals cudaSupport [
    cupy
    flashinfer-cubin
    flashinfer-jit-cache
    flashinfer-python
    nvidia-cudnn-frontend
<<<<<<< HEAD
<<<<<<< HEAD
    nvidia-ml-py
=======
<<<<<<< HEAD
    nvidia-ml-py
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    nvidia-ml-py
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Imported unconditionally by the MiniMax-M3 kernel warmup on CUDA
    quack-kernels
    tokenspeed-mla
  ]
  ++ lib.optionals (cudaSupport || rocmSupport) [
    xformers # Only depended on by Pixtral. Removed in vllm-project/vllm#52185.
  ]
  ++ lib.optionals rocmSupport [
    amd-aiter
    amd-quark
    rocmPackages.rocminfo
    amdsmi
    datasets
    peft
    timm
  ];

  optional-dependencies = {
    audio = [
      librosa
      soundfile
      mistral-common
    ]
    ++ mistral-common.optional-dependencies.audio;
  };

  dontUseCmakeConfigure = true;
  cmakeFlags = [
  ]
  ++ lib.optionals cudaSupport [
    (lib.cmakeFeature "DEEPSELECT_SRC_DIR" (lib.getDev deepselect).outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_CUTLASS" (lib.getDev cutlass).outPath)
    (lib.cmakeFeature "FLASH_KDA_SRC_DIR" (lib.getDev flashkda).outPath)
    (lib.cmakeFeature "FLASH_MLA_SRC_DIR" (lib.getDev flashmla).outPath)
    (lib.cmakeFeature "FMHA_SM100_SRC_DIR" (lib.getDev fmha-sm100).outPath)
    (lib.cmakeFeature "VLLM_FLASH_ATTN_SRC_DIR" (lib.getDev vllm-flash-attn').outPath)
    (lib.cmakeFeature "TORCH_CUDA_ARCH_LIST" gpuTargetString)
    (lib.cmakeFeature "CUTLASS_NVCC_ARCHS_ENABLED" cudaPackages.flags.cmakeCudaArchitecturesString)
    (lib.cmakeFeature "CUDA_TOOLKIT_ROOT_DIR" "${symlinkJoin {
      name = "cuda-merged-${cudaPackages.cudaMajorMinorVersion}";
      paths = builtins.concatMap getAllOutputs mergedCudaLibraries;
    }}")
    (lib.cmakeBool "CAFFE2_USE_CUDNN" true)
    (lib.cmakeBool "CAFFE2_USE_CUFILE" true)
    (lib.cmakeBool "CUTLASS_ENABLE_CUBLAS" true)
  ];

  env = {
    VLLM_REQUIRE_RUST_FRONTEND = "1";
    VLLM_VERSION_OVERRIDE = finalAttrs.version;
  }
  // lib.optionalAttrs cudaSupport {
    VLLM_TARGET_DEVICE = "cuda";
    CUDA_HOME = "${lib.getDev cudaPackages.cuda_nvcc}";
    TRITON_KERNELS_SRC_DIR = "${lib.getDev triton-kernels}/python/triton_kernels/triton_kernels";
    TML_FA4_SRC_DIR = "${lib.getDev tml-fa4}";
  }
  // lib.optionalAttrs rocmSupport {
    VLLM_TARGET_DEVICE = "rocm";
    PYTORCH_ROCM_ARCH = gpuTargetString;
    # vLLM's CMake logic checks `ROCM_PATH` to decide whether HIP/ROCm is available.
    ROCM_PATH = "${rocmPackages.clr}";
    TRITON_KERNELS_SRC_DIR = "${lib.getDev triton-kernels}/python/triton_kernels/triton_kernels";
    HIPFLAGS = rocmExtraIncludeFlags;
    CXXFLAGS = rocmExtraIncludeFlags;
  }
  // lib.optionalAttrs cpuSupport {
    VLLM_TARGET_DEVICE = "cpu";
    VLLM_VERSION_OVERRIDE = "${finalAttrs.version}+cpu";
    FETCHCONTENT_SOURCE_DIR_ONEDNN = oneDnnSrc.outPath;
  }
  // lib.optionalAttrs emptyDevice {
    VLLM_TARGET_DEVICE = "empty";
  };

  preConfigure = ''
    # See: https://github.com/vllm-project/vllm/blob/v0.7.1/setup.py#L75-L109
    # There's also NVCC_THREADS but Nix/Nixpkgs doesn't really have this concept.
    export MAX_JOBS="$NIX_BUILD_CORES"
  ''
  # ACL is built in-tree (into $ACL_ROOT_DIR/build), so it needs a writable copy
  + lib.optionalString useAcl ''
    cp -r --no-preserve=mode ${arm-compute-library-src} "$NIX_BUILD_TOP/arm_compute-src"
    export ACL_ROOT_DIR="$NIX_BUILD_TOP/arm_compute-src"
  ''
  # DeepGEMM is built in-place, so need to copy it into src
  + lib.optionalString cudaSupport ''
    cp -r --no-preserve=mode ${(lib.getDev deepgemm).outPath} deepgemm-src
    export DEEPGEMM_SRC_DIR=deepgemm-src
  '';

  pythonImportsCheck = [ "vllm" ];

  # vLLM detects the CPU platform from the "+cpu" suffix.
  dontCheckPythonMetadata = cpuSupport;

  makeWrapperArgs =
    lib.optionals (cudaSupport && cudaPackages ? nccl) [
      "--set"
      "VLLM_NCCL_SO_PATH"
      "${cudaPackages.nccl}/lib/libnccl.so"
    ]
    ++ lib.optionals cudaSupport [
      "--set"
      "CUDA_HOME"
      "${cudaHome}"

      "--set"
      "CUDA_PATH"
      "${cudaHome}"
    ]
    ++ lib.optionals rocmSupport [
      "--set"
      "HIP_DEVICE_LIB_PATH"
      "${rocmPackages.rocm-device-libs}/amdgcn/bitcode"

      "--prefix"
      "PATH"
      ":"
      "${rocmPackages.clr}/bin:${bash}/bin"
    ];

  passthru = {
    # make internal dependency available to overlays
    vllm-flash-attn = vllm-flash-attn';
    inherit cudaHome;
    # updates the cutlass fetcher instead
    skipBulkUpdate = true;
  };

  meta = {
    description = "High-throughput and memory-efficient inference and serving engine for LLMs";
    changelog = "https://github.com/vllm-project/vllm/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/vllm-project/vllm";
    license = lib.licenses.asl20;
    mainProgram = "vllm";
    maintainers = with lib.maintainers; [
      happysalada
      lach
      daniel-fahey
      LunNova # esp. for ROCm
    ];
    badPlatforms = [
      # CMake Error at cmake/cpu_extension.cmake:188 (message):
      #   vLLM CPU backend requires AVX512, AVX2, Power9+ ISA, S390X ISA, ARMv8 or
      #   RISC-V support.
      "aarch64-darwin"
    ];
  };
})
