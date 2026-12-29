{
  lib,
  stdenv,
  pkgs,
  buildPythonPackage,
  fetchFromGitHub,
  python,
  pythonAtLeast,

  # nativeBuildInputs
  gitMinimal,
  # cuda-only:
  autoPatchelfHook,

  # build-system
  certifi,
  cmake,
  packaging,
  pyyaml,
  setuptools,
  zstd,

  # dependencies
  # coremltools, (unpackaged)
  flatbuffers,
  hydra-core,
  mpmath,
  numpy,
  omegaconf,
  pandas,
  py-cpuinfo,
  pytorch-tokenizers,
  requests,
  ruamel-yaml,
  sympy,
  tabulate,
  torch,
  torchao,
  typing-extensions,

  # tests
  expecttest,
  filelock,
  gguf,
  hypothesis,
  kgb,
  matplotlib,
  parameterized,
  perl,
  pillow,
  pytest-json-report,
  pytest-rerunfailures,
  pytestCheckHook,
  torchaudio,
  transformers,
  writableTmpDirAsHomeHook,
  yaspin,

  cudaSupport ? torch.cudaSupport,
  cudaPackages,
}:
let
  # The Cortex-M backend fetches CMSIS-NN through `FetchContent` at configure time.
  # Tag taken from `CMSIS_NN_VERSION` in `backends/cortex_m/CMakeLists.txt`.
  cmsis-nn-src = fetchFromGitHub {
    owner = "ARM-software";
    repo = "CMSIS-NN";
    tag = "v8.1.0";
    hash = "sha256-2nVWXj/cN8I57GAQoIEbdCSI3n0KRUmZGCLq0BFqF6M=";
  };
in
buildPythonPackage.override { inherit (torch) stdenv; } (finalAttrs: {
  pname = "executorch";
  version = "1.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytorch";
    repo = "executorch";
    tag = "v${finalAttrs.version}";

    # The ExecuTorch repo must be cloned into a directory named exactly `executorch`.
    # See https://github.com/pytorch/executorch/issues/6475 for progress on a fix for this restriction.
    name = "executorch";

    fetchSubmodules = true;
    hash = "sha256-foq3t2s5nT1z6D3vb7GJt37xVLMyxcEBTVVg8jA1XnQ=";
  };

  postPatch =
    # Hardcode the default flatc binary path to the nixpkgs flatc
    ''
      substituteInPlace exir/_serialize/_flatbuffer.py \
        --replace-fail \
          '_flatc_cached_path = os.getenv("FLATC_EXECUTABLE", "flatc")' \
          '_flatc_cached_path = os.getenv("FLATC_EXECUTABLE", "${lib.getExe pkgs.flatbuffers}")'
    ''
    # Relax build-system dependencies
    + ''
      substituteInPlace pyproject.toml \
        --replace-fail '"pip>=23",' "" \
        --replace-fail "cmake>=3.26,<4.0.0" "cmake" \
        --replace-fail "\"patchelf; sys_platform == 'linux'\"," ""
    ''
    # CMake 4 dropped support of versions lower than 3.5, versions lower than 3.10 are deprecated.
    # https://github.com/NixOS/nixpkgs/issues/445447
    + ''
      substituteInPlace backends/xnnpack/third-party/pthreadpool/CMakeLists.txt \
        --replace-fail \
          "CMAKE_MINIMUM_REQUIRED(VERSION 3.5 FATAL_ERROR)" \
          "CMAKE_MINIMUM_REQUIRED(VERSION 3.10 FATAL_ERROR)"
    ''
    # Fix build with GCC>=15
    + ''
      substituteInPlace third-party/flatcc/include/flatcc/portable/grisu3_print.h \
        --replace-fail \
          'static char hexdigits[16] = "0123456789ABCDEF";' \
          'static char hexdigits[17] = "0123456789ABCDEF";'
    ''
    # The Nix cc wrapper injects torch.dev/include after CMake's -I paths.
    # Use the other installed header copy for full-Torch targets.
    # https://github.com/pytorch/executorch/pull/26198
    + ''
      substituteInPlace tools/cmake/Utils.cmake \
        --replace-fail \
          'target_include_directories(''${target} BEFORE PRIVATE ''${TORCH_INCLUDE_DIRS})' \
          'target_include_directories(''${target} BEFORE PRIVATE ${torch}/${python.sitePackages}/torch/include ''${TORCH_INCLUDE_DIRS})'
    ''
    # Fix interpreter paths in test tools generated at runtime.
    + ''
      substituteInPlace \
        .ci/scripts/tests/test_install_pinned_pytorch.py \
        .ci/scripts/tests/test_setup_webgpu_linux_deps.py \
        --replace-fail '#!/usr/bin/env python3' '#!${python.interpreter}'
      substituteInPlace \
        .ci/scripts/tests/test_muse_glimmer_batching_workload.py \
        .ci/scripts/tests/test_torchci_workflow.py \
        --replace-fail \
          '#!/bin/bash' \
          '#!${stdenv.shell}'
    '';

  env = {
    BUILD_VERSION = finalAttrs.version;

    # Can't use cmakeFlags since we do not control invocation of cmake.
    # But the build script is sensitive to this env variable.
    # Fixes:
    #  Some binaries contain forbidden references to /build/. Check the error above!
    CMAKE_ARGS = toString [
      (lib.cmakeBool "CMAKE_SKIP_BUILD_RPATH" true)

      # For some cmake-tier reason, cmakeBool does not work here
      (lib.cmakeFeature "EXECUTORCH_BUILD_CUDA" (if cudaSupport then "ON" else "OFF"))

      # Avoid fetching CMSIS-NN from the network
      (lib.cmakeFeature "CMSIS_NN_LOCAL_PATH" cmsis-nn-src.outPath)
    ];
  }
  // lib.optionalAttrs cudaSupport {
    TORCH_CUDA_ARCH_LIST = lib.concatStringsSep ";" torch.cudaCapabilities;
  };

  build-system = [
    certifi
    cmake
    packaging
    pyyaml
    setuptools
    zstd
  ];
  dontUseCmakeConfigure = true;

  nativeBuildInputs = [
    gitMinimal
  ]
  ++ lib.optionals cudaSupport [
    autoPatchelfHook
    cudaPackages.cuda_nvcc
  ];

  buildInputs = lib.optionals cudaSupport [
    cudaPackages.cuda_cudart
    cudaPackages.cuda_nvrtc
    cudaPackages.libcurand
  ];

  pythonRemoveDeps = [
    # unpackaged
    "coremltools"
    # Only required by coremltools
    "scikit-learn"

    # Test dependencies that should not be listed in runtime dependencies
    "pytest"
    "pytest-json-report"
    "pytest-rerunfailures"
    "pytest-xdist"
  ]
  # Upstream declares the PyPI CUDA runtime wheel for CUDA builds (`_cuda_dependencies()` in setup.py).
  # We provide libcudart through `cudaPackages.cuda_cudart` instead.
  ++ lib.optionals cudaSupport [
    "nvidia-cuda-runtime"
    "nvidia-cuda-runtime-cu12"
  ];
  pythonRelaxDeps = [
    "mpmath"
  ];
  dependencies = [
    # coremltools (unpackaged)
    flatbuffers
    hydra-core
    mpmath
    numpy
    omegaconf
    packaging
    pandas
    py-cpuinfo
    pytorch-tokenizers
    pyyaml
    requests
    ruamel-yaml
    sympy
    tabulate
    torch
    torchao
    typing-extensions
  ];

  pythonImportsCheck = [ "executorch" ];

  nativeCheckInputs = [
    expecttest
    filelock
    gguf
    hypothesis
    kgb
    matplotlib
    parameterized
    # Used by the `scripts/lint_*.sh` scripts exercised in `.ci/scripts/tests`
    perl
    pillow
    pytest-json-report
    pytest-rerunfailures
    pytestCheckHook
    torchaudio
    transformers
    writableTmpDirAsHomeHook
    yaspin
  ];

  disabledTestPaths = [
    # Require unpackaged coremltools
    "backends/apple/coreml/*"
    "export/tests/test_target_recipes.py"

    # Try to download models from HuggingFace hub
    "extension/llm/tokenizers/test/test_hf_tokenizer.py"

    # Compares the vendored tokenizers version to the installed pytorch-tokenizers
    # AssertionError: '1.5.0' != '1.4.0'
    "extension/llm/tokenizers/test/test_python_bindings.py::TestPythonBindings::test_version"

    # Required unmaintained and removed `torchtune`
    "examples/models/llama/tests/test_convert_weights.py"
    "examples/models/llama3_2_vision/preprocess/test_preprocess.py"
    "examples/models/llama3_2_vision/text_decoder/test/test_text_decoder.py"
    "examples/models/llama3_2_vision/vision_encoder/test/test_vision_encoder.py"
    "exir/tests/test_memory_format_ops_pass.py"
    "extension/llm/modules/test/test_attention.py"
    "extension/llm/modules/test/test_kv_cache.py"
    "extension/llm/modules/test/test_position_embeddings.py"
    "extension/llm/modules/test/test_turboquant_kv_cache.py"
  ];

  disabledTests = [
    # RuntimeError: Failed to execute method forward, error: 0x20
    # [method.cpp:70] Backend BackendWithCompilerDemo is not registered
    "test_compatibility_in_runtime"
    "test_compatibility_in_runtime_edge_program_manager"
    "test_emit_lowered_backend_module_end_to_end"
    "test_multi_method_end_to_end"
    "test_runtime_rejects_a_shared_delegate_with_scratch"
    "test_shared_delegate_matches_separate_calls_at_runtime"

    # AssertionError (Numerical comparison fails)
    "test_sdpa_with_cache_seq_len_13"
    "test_sdpa_with_custom_quantized_seq_len_130_gqa"
    "test_within_transformer"

    # RuntimeError: torch.histc: range of [-nan, -nan] is not finite
    "test_activation_fusion_conv_transpose_relu"

    # Try to download models from the internet
    "test_all_models_with_recipes"
    "test_dl3_export_to_executorch"
    "test_efficient_sam_export_to_executorch"
    "test_ic3_export_to_executorch"
    "test_mobilenet_v3"
    "test_mobilenet_v3_xnnpack"
    "test_mv2_export_to_executorch"
    "test_mv3_export_to_executorch"
    "test_resnet18_export_to_executorch"
    "test_resnet50_export_to_executorch"
    "test_vit_export_to_executorch"

    # subprocess.CalledProcessError: Command '['git', 'rev-parse', 'HEAD:third-party/ao']'
    "test_explicit_torchao_source_build_is_kept"

    # ModuleNotFoundError: No module named 'torchtune'
    "test_download_and_convert_cli_exposes_converter_callback"
    "test_registered_model_families_have_eager_routes"

    # AssertionError: assert [{'repo_id': ...oken': False}] == [{'repo_id': ...oken': False}]
    # huggingface-hub now retries on HTTP 429 by itself
    "test_hf_snapshot_retries_rate_limited_repo_tree"

    # Flaky:
    #   AssertionError: Output 0 does not match reference output.
    "test_fp32_conv2d_bn"
    "test_fp32_conv2d_bn"
    "test_q8_conv_batch_norm_fusion"
    "test_qs8_conv_transpose_2d_quantize_per_channel_multi_axis"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    # ValueError: badly formed help string
    "test_with_config"
    "test_with_config_and_cli"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64) [
    # RuntimeError: Error in dlopen:
    # /tmp/AP8CBk/vision_encoder/data/aotinductor/model/chm6ca425mbz7jdmmwcbnyrm6x6tedrfmaoyr4vee625vxhjibbt.wrapper.so:
    # cannot enable executable stack as shared object requires: Invalid argument
    "TestImageTransform"
    "test_flamingo_vision_encoder"
    "test_llama3_2_text_decoder_aoti"
    "test_tile_positional_embedding_aoti"
  ];

  meta = {
    description = "On-device AI across mobile, embedded and edge for PyTorch";
    homepage = "https://github.com/pytorch/executorch";
    changelog = "https://github.com/pytorch/executorch/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    badPlatforms = [
      # Many tests segfault. Supporting this platform will need additional work
      "aarch64-linux"
      # Compilation errors on Darwin
      lib.systems.inspect.patterns.isDarwin
    ];
  };
})
