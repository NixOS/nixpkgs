{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  nix-update-script,
  python,

  # build-system
  setuptools,
  setuptools-scm,

  # dependencies
  huggingface-hub,
  ninja,
  numpy,
  nvidia-ml-py,
  omegaconf,
  packaging,
  pulp,
  pydantic,
  pyyaml,
  regex,
  rich,
  safetensors,
  scipy,
  torch,
  tqdm,

  # optional-dependencies
  accelerate,
  cppimport,
  datasets,
  deepspeed,
  diffusers,
  fire,
  httpx,
  hydra-core,
  immutabledict,
  lief,
  lru-dict,
  ml-dtypes,
  nltk,
  onnx,
  onnx-graphsurgeon,
  onnxconverter-common,
  onnxruntime,
  onnxscript,
  onnxslim,
  pandas,
  peft,
  polygraphy,
  sentencepiece,
  tiktoken,
  transformers,
  typeguard,

  # tests
  pytest-rerunfailures,
  pytest-timeout,
  pytestCheckHook,
  timm,
  torch-geometric,
  torchvision,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "nvidia-modelopt";
  version = "0.49.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "Model-Optimizer";
    tag = finalAttrs.version;
    hash = "sha256-bZpGfe3XxddR7VRWVG2Nl+HAXawI4zInOhzrSF+gDhE=";
  };

  patches = [
    # ONNX 1.24 rejects FP4 tensors with IR 10; backport the pending upstream fix:
    # https://github.com/NVIDIA/Model-Optimizer/pull/3619
    ./onnx-ir-version.patch
  ];

  # Don't apply upstream's per-test wall-clock timeouts: the ONNX tests that run a large Conv (test_conv_isinf_*)
  # exceed them on busy builders.
  postPatch = ''
    substituteInPlace tests/conftest.py \
      --replace-fail \
        "item.add_marker(pytest.mark.timeout(_DEFAULT_TIMEOUT[group]))" \
        "pass"
  '';

  build-system = [
    setuptools
    setuptools-scm
  ];

  # setuptools is a run-time dependency: torch.utils.cpp_extension, used to JIT-compile the CUDA kernels, imports it.
  dependencies = [
    ninja
    numpy
    nvidia-ml-py
    omegaconf
    packaging
    pulp
    pydantic
    pyyaml
    regex
    rich
    safetensors
    scipy
    setuptools
    torch
    tqdm
  ];

  optional-dependencies = {
    # Left out: CuPy, an optional GPU accelerator for INT4 ONNX quantization, which falls back to NumPy.
    onnx = [
      cppimport
      lief
      ml-dtypes
      onnx
      onnx-graphsurgeon
      onnxconverter-common
      onnxruntime
      onnxscript
      onnxslim
      polygraphy
    ];
    # 0.49.0 is tested with transformers 5.5 to 5.23 and warns on import with newer ones.
    # Left out: wonderwords, used to generate the RULER calibration dataset for sparse attention, isn't packaged.
    hf = [
      accelerate
      datasets
      deepspeed
      diffusers
      httpx
      huggingface-hub
      nltk
      peft
      sentencepiece
      tiktoken
      transformers
    ];
    puzzletron = [
      fire
      hydra-core
      immutabledict
      lru-dict
      pandas
      typeguard
    ];
  };

  # modelopt.onnx.quantization.extensions builds the INT4 packing extension with cppimport on first use, next to its
  # source, which is read-only in the store (it falls back to NumPy then). Build it here instead. This happens after
  # fixupPhase because cppimport validates the extension by a checksum it appends to the shared object, which stripping
  # would remove.
  nativeBuildInputs = [ cppimport ];

  # Without debug info, which would keep references to the compiler, glibc's headers and pybind11 in the runtime
  # closure, and without the rendered source (cppimport's input to the compiler), which loading doesn't need.
  postFixup = ''
    src_dir="$out/${python.sitePackages}/modelopt/onnx/quantization/src"
    CXXFLAGS=-g0 python -c 'import cppimport, sys; cppimport.build_filepath(sys.argv[1])' \
      "$src_dir/modelopt_round_and_pack_ext.cpp"
    rm "$src_dir/.rendered.modelopt_round_and_pack_ext.cpp"
  '';

  # Check that the extension in $out loads from a read-only directory without a rebuild. `-P` keeps the source tree in
  # the working directory off sys.path. Importing modelopt.onnx needs the onnx extra, which only the check inputs have.
  postInstallCheck = ''
    src_dir="$out/${python.sitePackages}/modelopt/onnx/quantization/src"
    chmod a-w "$src_dir"
    PYTHONPATH="$out/${python.sitePackages}:$PYTHONPATH" python -P -c \
      'import modelopt.onnx.quantization.extensions as ext; assert ext.round_and_pack_ext is not None'
    chmod u+w "$src_dir"
  '';

  pythonImportsCheck = [
    "modelopt"
    "modelopt.torch"
    "modelopt.torch.quantization"
  ];

  nativeCheckInputs = [
    pytest-rerunfailures
    pytest-timeout
    pytestCheckHook
    timm
    torch-geometric
    torchvision
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.onnx;

  # Keep only strict marker checking; drop upstream's coverage, pytest-instafail and rerun options.
  pytestFlags = [
    "-oaddopts=--strict-markers"
  ];

  # A subset of the CPU unit tests: quantization, the conversion/save/restore machinery and the ONNX tooling.
  enabledTestPaths = [
    "tests/unit/onnx"
    "tests/unit/torch/opt"
    "tests/unit/torch/quantization"
    # Imports modelopt.torch without the hf extra's modules (and requests)
    "tests/unit/torch/test_import.py"
  ];

  disabledTests = [
    # This test bypasses Model Opt's serializer and hits PyTorch 2.15's hard-coded IR 10,
    # which ONNX 1.24 rejects for FLOAT4E2M1 (IR 11 required).
    # https://github.com/NVIDIA/Model-Optimizer/issues/3616
    "test_private_table_preserves_nvfp4_carrier_dtype"
  ];

  disabledTestPaths = lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # ONNX Runtime 1.32 rejects FP16 scales in QLinear* nodes on aarch64.
    "tests/unit/onnx/quantization/test_dla_qdq_rules.py::test_dla_quantizes_adjacent_layers"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Div-scalar_shape2-True-True-False-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Div-scalar_shape2-True-True-True-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Mul-scalar_shape0-False-True-False-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Mul-scalar_shape0-False-True-True-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Mul-scalar_shape1-False-True-False-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Mul-scalar_shape1-False-True-True-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Pad-scalar_shape3-True-True-False-fp16]"
    "tests/unit/onnx/quantization/test_dla_scalar_constants.py::test_dla_preserves_scalar_operator_constants[Pad-scalar_shape3-True-True-True-fp16]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-scale-False-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-scale-False-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-scale-True-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-scale-True-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-zero_point-False-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-zero_point-False-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-zero_point-True-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[scalar-zero_point-True-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-scale-False-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-scale-False-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-scale-True-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-scale-True-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-zero_point-False-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-zero_point-False-fp16-True]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-zero_point-True-fp16-False]"
    "tests/unit/onnx/quantization/test_quantization_initializer_names.py::test_quantization_preserves_existing_parameter_initializers[vector-zero_point-True-fp16-True]"

    # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
    # RuntimeError: Failed to initialize cpuinfo!
    # This one also fails outside the sandbox on aarch64 (an NVIDIA GB10): oneDNN can't create a float16 convolution
    "tests/unit/torch/opt/test_chaining.py::test_chained_modes_preserve_forward_patching_during_quantize"

    # ONNX Runtime's INT8 kernels on aarch64 differ from eager beyond this test's tolerance
    # (absolute error up to 0.021 observed).
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_activation_only_pooling[int8-all]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_activation_only_pooling[int8-pool-only]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_fp16_int4_awq_at_opset23"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp16-small-weights-dtype0]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp16-small-weights-dtype1]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp16-zero-activation-calibration-dtype0]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp16-zero-activation-calibration-dtype1]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp16-zero-weights-dtype0]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp16-zero-weights-dtype1]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp32-small-weights-dtype1]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp32-zero-activation-calibration-dtype1]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_exports_small_calibrated_fp8_weights[fp32-zero-weights-dtype1]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_int8_pool_only_fp16_keeps_small_scale"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_int8_scale_underflow_matches_eager_or_rejects[fp16-source-weights]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_int8_scale_underflow_matches_eager_or_rejects[fp16-weights]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_int8_scale_underflow_matches_eager_or_rejects[half-qdq]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_int8_scale_underflow_matches_eager_or_rejects[half-qdq-subnormal]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_int8_scale_underflow_matches_eager_or_rejects[half-qdq-subnormal-output]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_helper_keeps_eager_types_when_capture_bypasses_quantized_linear[int4]"
    "tests/unit/torch/quantization/test_dynamo_onnx_export.py::test_int8_fp16_bias_preserves_source_dtype"
    "tests/unit/torch/quantization/test_forward_patching.py::test_quantize_calibration_calls_quantizers_with_runtime_forward_patch"
    "tests/unit/torch/quantization/test_ggml_backend.py"
    "tests/unit/torch/quantization/test_ggml_gptq.py"
    "tests/unit/torch/quantization/test_gsq_candidates.py::test_alternatives_can_change_native_fields_and_improve_reconstruction"
    "tests/unit/torch/quantization/test_gsq_candidates.py::test_common_scale_uses_native_rounding_and_preserves_selected_fields"
    "tests/unit/torch/quantization/test_gsq_candidates.py::test_incumbent_preserves_external_payload_and_decoding"
    "tests/unit/torch/quantization/test_gsq_candidates.py::test_zero_scale_keeps_one_candidate_and_canonical_zero_payload"
    "tests/unit/torch/quantization/test_int8_tensor.py::test_int8_compress_keeps_small_fp16_channel"
    "tests/unit/torch/quantization/test_int8_tensor.py::test_int8_quantize_matches_fp32[layout0-weight0-dtype0]"
    "tests/unit/torch/quantization/test_int8_tensor.py::test_int8_quantize_matches_fp32[layout1-weight1-dtype0]"
    "tests/unit/torch/quantization/test_int8_tensor.py::test_int8_quantize_matches_fp32[layout2-weight2-dtype0]"
    "tests/unit/torch/quantization/test_iq1_s.py"
    "tests/unit/torch/quantization/test_iq2_xs.py"
    "tests/unit/torch/quantization/test_iq_formats.py"
    "tests/unit/torch/quantization/test_lsq.py::TestEnableLSQ::test_learnable_amax_uses_input_dtype[dtype0]"
    "tests/unit/torch/quantization/test_lsq.py::TestLSQWeightIteration::test_multiple_singular_weight_quantizers_use_their_weight_dtypes"
    "tests/unit/torch/quantization/test_q8_0.py"
    "tests/unit/torch/quantization/test_repair_formats.py"
    "tests/unit/torch/quantization/test_tensor_quant_cpu.py::TestFakeTensorQuantCPU::test_overflow_fp16"
    "tests/unit/torch/quantization/test_tensor_quant_cpu.py::test_registered_cpu_quantize_matches_eager[block-dtype1]"
    "tests/unit/torch/quantization/test_tensor_quant_cpu.py::test_registered_cpu_quantize_matches_eager[per_axis-dtype1]"
    "tests/unit/torch/quantization/test_tensor_quant_cpu.py::test_registered_cpu_quantize_matches_eager[scalar-dtype1]"
  ];

  __darwinAllowLocalNetworking = true;

  passthru = {
    # nix-update's default source, the releases feed, also lists upstream's development tags (such as 0.50.0dev) as
    # stable versions. GitHub's release list leaves them out and marks the release candidates as prereleases.
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
  }
  // lib.optionalAttrs torch.cudaSupport {
    # Quantizes with the CUDA kernels, which torch.utils.cpp_extension JIT-compiles on first use.
    gpuCheck = finalAttrs.finalPackage.overrideAttrs (prevAttrs: {
      requiredSystemFeatures = [ "cuda" ];

      # buildPythonPackage renames the check inputs (nativeCheckInputs to nativeInstallCheckInputs, checkInputs to
      # installCheckInputs), and overrideAttrs sees the renamed attributes. The CUDA packages are torch's, so the kernels
      # build with the CUDA release torch uses.
      # torch.utils.cpp_extension runs `ninja` from PATH (as a dependency, it is only on PYTHONPATH) and takes the prefix
      # of the `nvcc` on PATH as its CUDA home.
      nativeInstallCheckInputs = prevAttrs.nativeInstallCheckInputs ++ [
        torch.cudaPackages.cuda_nvcc
        ninja
      ];

      # The kernels include the CUDA runtime's headers and link against it. It propagates CCCL's headers and, from CUDA
      # 13.0, the CRT's.
      installCheckInputs = prevAttrs.installCheckInputs ++ [ torch.cudaPackages.cuda_cudart ];

      # Bound the parallelism of the ninja builds torch.utils.cpp_extension runs.
      preCheck = (prevAttrs.preCheck or "") + ''
        export MAX_JOBS="$NIX_BUILD_CORES"
      '';

      enabledTestPaths = [
        # Compiles the tensor_quant, FP8 and MX extensions
        "tests/gpu/_extensions/test_torch_extensions.py"
        # Fake quantization with the compiled tensor_quant extension
        "tests/gpu/torch/quantization/test_tensor_quant_cuda.py"
        "tests/gpu/torch/quantization/test_quantize_cuda.py"
      ];
    });
  };

  meta = {
    description = "Library of model optimization techniques such as quantization, pruning, distillation and speculative decoding";
    homepage = "https://github.com/NVIDIA/Model-Optimizer";
    changelog = "https://github.com/NVIDIA/Model-Optimizer/blob/${finalAttrs.src.rev}/CHANGELOG.rst";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ connorbaker ];
    teams = [ lib.teams.cuda ];
  };
})
