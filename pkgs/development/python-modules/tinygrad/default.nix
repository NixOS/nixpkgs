{
  lib,
  stdenv,
  config,
  buildPythonPackage,
  fetchFromGitHub,

  # patches
  replaceVars,
  addDriverRunpath,
  cudaPackages,
  llvmPackages,
  ocl-icd,
  rocmPackages,

  # build-system
  setuptools,

  # optional-dependencies
  # testing_minimal
  hypothesis,
  numpy,
  pytest-xdist,
  torch,
  z3-solver,
  # testing_unit
  capstone,
  gguf,
  openai,
  safetensors,
  tabulate,
  tqdm,
  # testing
  blobfile,
  boto3,
  bottle,
  librosa,
  networkx,
  nibabel,
  onnx,
  onnxruntime,
  opencv4,
  pandas,
  pillow,
  pycocotools,
  sentencepiece,
  tiktoken,
  transformers,

  # tests
  pytestCheckHook,
  writableTmpDirAsHomeHook,

  # passthru
  tinygrad,

  cudaSupport ? config.cudaSupport,
  rocmSupport ? config.rocmSupport,
}:

buildPythonPackage (finalAttrs: {
  pname = "tinygrad";
  version = "0.15.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tinygrad";
    repo = "tinygrad";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZQzJ/B/1JZYT1bdFP6GYSSLbsDwvgJ0YHUzsAEfkLL4=";
  };

  patches =
    let
      libExtension = stdenv.hostPlatform.extensions.sharedLibrary;
    in
    [
      (replaceVars ./patch-deps-paths.patch {
        libllvm = "${lib.getLib llvmPackages.llvm}/lib/libLLVM${libExtension}";
        libclang = "${lib.getLib llvmPackages.libclang}/lib/libclang${libExtension}";

        # Use the unwrapped variant to enable the "native" features currently unavailable in the sandbox
        clang = lib.getExe llvmPackages.clang-unwrapped;
      })
    ]
    ++ lib.optionals cudaSupport [
      (replaceVars ./patch-cuda-paths.patch {
        inherit (addDriverRunpath) driverLink;
        cuda_nvrtc = lib.getLib cudaPackages.cuda_nvrtc;

        # `cuda_fp16.h` and co. are needed at runtime to compile kernels
        cuda_cudart = lib.getInclude cudaPackages.cuda_cudart;
      })
    ]
    ++ lib.optionals rocmSupport [
      (replaceVars ./patch-rocm-paths.patch {
        comgr = lib.getLib rocmPackages.rocm-comgr;
        clr = lib.getLib rocmPackages.clr;
        rocm-llvm-objdump = lib.getExe' rocmPackages.llvm.llvm "llvm-objdump";
        llvm-objdump = lib.getExe' llvmPackages.llvm "llvm-objdump";
        hipcc = lib.getExe' rocmPackages.hipcc "hipcc";
      })
    ];

  postPatch = lib.optionalString stdenv.hostPlatform.isLinux (
    ''
      substituteInPlace tinygrad/runtime/autogen/opencl.py \
        --replace-fail \
          "dll = c.DLL('opencl', 'OpenCL')" \
          "dll = c.DLL('opencl', '${lib.getLib ocl-icd}/lib/libOpenCL.so')"

      substituteInPlace tinygrad/runtime/autogen/libc.py \
        --replace-fail \
          "dll = c.DLL('libc', 'c', use_errno=True)" \
          "dll = c.DLL('libc', '${lib.getLib stdenv.cc.libc}/lib/libc.so.6', use_errno=True)"
    ''
    # The CPU runtime links JIT-compiled kernels against `libm` (`DLL('m', 'm')`) and
    # `libgcc_s` (`DLL('rt', 'gcc_s')`), which are only looked up in FHS directories.
    + ''
      substituteInPlace tinygrad/runtime/support/c.py \
        --replace-fail \
          "'linux': [\"/usr/lib/wsl/lib/\"" \
          "'linux': [\"${lib.getLib stdenv.cc.libc}/lib\", \"${lib.getLib stdenv.cc.cc}/lib\", \"/usr/lib/wsl/lib/\""
    ''
  );

  __propagatedImpureHostDeps = lib.optional stdenv.hostPlatform.isDarwin "/usr/lib/libc.dylib";

  build-system = [ setuptools ];

  pythonRelaxDeps = [ "z3-solver" ];

  optional-dependencies = lib.fix (self: {
    testing_minimal = [
      hypothesis
      numpy
      pytest-xdist
      torch
      z3-solver
    ];
    testing_unit = self.testing_minimal ++ [
      capstone
      gguf
      openai
      safetensors
      tabulate
      tqdm
    ];
    testing = self.testing_unit ++ [
      blobfile
      boto3
      bottle
      librosa
      networkx
      nibabel
      onnx
      onnxruntime
      opencv4
      pandas
      pillow
      pycocotools
      sentencepiece
      tiktoken
      transformers
    ];
  });

  pythonImportsCheck = [
    "tinygrad"
    "tinygrad.runtime.autogen.libclang"
  ]
  ++ lib.optionals cudaSupport [
    "tinygrad.runtime.ops_cuda"
    "tinygrad.runtime.ops_nv"
  ]
  ++ lib.optionals rocmSupport [
    "tinygrad.runtime.ops_amd"
    "tinygrad.runtime.ops_hip"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "tinygrad.runtime.ops_metal"
  ];

  nativeCheckInputs = [
    llvmPackages.clang
    pytestCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.testing;

  disabledTests = [
    # Benign regression since safetensors >= 0.8.0
    #   json.decoder.JSONDecodeError: Expecting ',' delimiter: line 1 column 235 (char 234)
    "test_load_supported_types"

    # Fail on some CPUs
    #   RuntimeError: DNNL does not support bf16/f16 backward on the platform with avx2_vnni_2
    "test_conv2d_half"

    # Flaky:
    #   AssertionError: 2.1376906810000946 not less than 2.0
    "test_recursive_pad"
    # AssertionError: 23476983700 not greater than 60457564575 (performance test)
    "test_flops"
    # Assertion error: Items are not equal (actual: 127, desired: 126)
    "test_float_to_fp8e4m3_extreme_values"
    # Compares wall-clock scheduling times, fails on a loaded builder:
    #   AssertionError: 9.885309216237726 not less than 8 : 48.9ms -> 483.3ms
    "test_limit_bufs_linear_scaling"

    # Fatal Python error: Aborted
    "test_fuzz_allreduce"

    # Require internet access
    "testCopySHMtoDefault"
    "test_bn_alone"
    "test_bn_linear"
    "test_bn_mnist"
    "test_car"
    "test_chicken"
    "test_conv_mnist"
    "test_data_parallel_resnet"
    "test_dataset_is_realized"
    "test_e2e_big"
    "test_fetch_small"
    "test_gguf_load_no_tensor_leak"
    "test_hevc_parser"
    "test_huggingface_enet_safetensors"
    "test_index_mnist"
    "test_linear_mnist"
    "test_llama_basic"
    "test_llama_bytes"
    "test_llama_continued_conversation"
    "test_llama_control_char"
    "test_llama_early_tokenize"
    "test_llama_pat"
    "test_llama_repeat"
    "test_llama_special1"
    "test_llama_special2"
    "test_load_convnext"
    "test_load_enet"
    "test_load_enet_alt"
    "test_load_gpt2_q4_1"
    "test_load_llama2bfloat"
    "test_load_resnet"
    "test_load_sample_q6_k"
    "test_load_tinyllama_q4_0"
    "test_load_tinyllama_q8_0"
    "test_long_cached_prompt_matches_fresh_tokenization"
    "test_mnist_val"
    "test_resnet"
    "test_shufflenet"
    "test_transcribe_batch12"
    "test_transcribe_batch21"
    "test_transcribe_file1"
    "test_transcribe_file2"
    "test_transcribe_long"
    "test_transcribe_long_no_batch"
    "test_vgg7"
    # Downloads external model each time.
    # Skipped when building on Hydra (no network access),
    # but interferes with local builds
    "test_xlm_roberta_large"
    # RuntimeError: Calculated output H: 0 W: 5 must be >= 1 in every dimension (input H: 5, W: 5)
    "test_pad_reflect_mode"
    "test_pad_replicate_mode"
    # Exception: backward pass tensor 0 failed shape (5,)
    "test_clip"

    # Failures after the v0.15.0 refactoring (HCQ2, renderer rewrites)
    # Segfault (worker crashed)
    "test_gpu_we_dont_have"
    "test_matmul_kernel"
    "test_simple_add_kernel"
    "test_upcast_with_locals"
    "test_local_barrier_after_ended_loop"
    "test_loop_local_barrier_inner_loop_load"
    "test_split_loop_local_barrier"
    "test_upcast_split_range"
    "test_index_wmma_after_range"
    # Segfault instead of expected exit code 1
    "test_unsupported_instruction_raises"
    "test_unsupported_instruction_raises_cpu"
    # AssertionError: binary mismatch
    "test_full_program"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Fail with AssertionError
    "test_casts_from"
    "test_casts_to"
    "test_float_cast_to_unsigned_underflow"
    "test_int8"
    "test_int8_to_uint16_negative"
    "test_zero_copy_from_default_to_cpu"

    # RuntimeError: Failed to initialize cpuinfo!
    "test_conv2d_half"
    "test_gemm_fp16"
    "test_softmax_dtype"

    # Cross-compiles for x86_64 and disassembles with the host `objdump`, which only
    # knows about aarch64:
    #   objdump: can't disassemble for architecture UNKNOWN!
    "test_arch_feats"

    # NaN payload propagation differs from x86:
    #   AssertionError: 2143289347 != 2143289345 : mul(0x7fc00001, 0x7f800003)
    "test_mul_nan_priority"

    # Exception: forward pass failed shape
    "test_simple_padding_conv1d"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Flaky (pass when running a smaller set of tests: tests/unit/*, but not within the full test suite)
    # AttributeError: module 'tinygrad.runtime.autogen.libclang' has no attribute 'clang_parseTranslationUnit'
    "test_gen_from_header"
    "test_struct_ordering"

    # Exception: forward pass failed shape (2, 3, 64, 64)
    "test_cast"
  ];

  disabledTestPaths = [
    # Require internet access
    "test/amd/test_llvm.py"
    "test/amd/test_pdf.py"
    "test/models/test_whisper.py"
    "test/testextra/test_lr_scheduler.py"

    # Files under this directory are not considered as tests by upstream and should be skipped
    "extra/"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Fatal Python error: Aborted
    # in ...onnxruntime/capi/_pybind_state.py", line 32 in <module>
    "test/models/test_onnx.py"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # urllib.error.URLError: <urlopen error [SSL: CERTIFICATE_VERIFY_FAILED]
    # certificate verify failed: self-signed certificate in certificate chain (_ssl.c:1032)>
    "test/models/test_whisper.py"
  ];

  __darwinAllowLocalNetworking = true;

  passthru = {
    tests = {
      withCuda = tinygrad.override { cudaSupport = true; };
      withRocm = tinygrad.override { rocmSupport = true; };
    };

    gpuCheck = tinygrad.overridePythonAttrs (old: {
      requiredSystemFeatures = [ "cuda" ];

      disabledTests = (old.disabledTests or [ ]) ++ [
        # Require internet access
        "TestWhisper"
        "test_hevc_decode"

        # AssertionError: Not equal to tolerance
        "test_fp8e5m2"
        "test_svd_general"

        # TypeError: unsupported operand type(s) for //: 'method' and 'int'
        "TestFP8Linear"
      ];

      pytestFlags = (old.pytestFlags or [ ]) ++ [
        # When running in parallel, with GPU support, some tests become flaky:
        # RuntimeError: Wait timeout: 30000 ms! (the signal is not set to 153, but 151)
        "--maxprocesses=1"
      ];
    });
  };

  meta = {
    description = "Simple and powerful neural network framework";
    homepage = "https://github.com/tinygrad/tinygrad";
    changelog = "https://github.com/tinygrad/tinygrad/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      GaetanLepage
      sarahec
    ];
  };
})
