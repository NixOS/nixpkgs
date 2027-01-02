{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  attn-gym,
  datasets,
  einops,
  grain,
  pillow,
  pyarrow,
  renderers,
  safetensors,
  spmd-types,
  tensorboard,
  tokenizers,
  torch,
  torch-checkpointing,
  torch-remat,
  wandb,

  # tests
  expecttest,
  flash-linear-attention,
  gitMinimal,
  pytestCheckHook,
  tomli-w,
  torchvision,
  transformers,
  triton,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "torchtitan";
  version = "0.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytorch";
    repo = "torchtitan";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I3zy0FpOV38S0ZdmIT2FKEMTkfzcAuVmzP7MZ5HILdE=";
  };

  patches = [
    # Backport of https://github.com/pytorch/torchtitan/pull/6960 for attn-gym 0.0.22
    ./attn-gym-0.0.22.patch
  ];

  # attn-gym 0.0.21 renamed its cudnn GDN/KDA backend to warpdrive
  # https://github.com/meta-pytorch/attention-gym/pull/871
  postPatch = ''
    substituteInPlace torchtitan/models/common/attn_gym.py \
      --replace-fail \
        "impl.cudnn" \
        "impl.warpdrive" \
      --replace-fail \
        "ChunkGdnCudnnPacked" \
        "ChunkGdnWarpdrivePacked" \
      --replace-fail \
        "ChunkKdaCudnn" \
        "ChunkKdaWarpdrive"

    substituteInPlace torchtitan/models/common/attention/gdn.py \
      --replace-fail \
        "ChunkGdnCudnnPacked" \
        "ChunkGdnWarpdrivePacked"

    substituteInPlace torchtitan/models/common/attention/kda.py \
      --replace-fail \
        "ChunkKdaCudnn" \
        "ChunkKdaWarpdrive"
  '';

  build-system = [
    setuptools
  ];

  pythonRelaxDeps = [
    "attn-gym"
    "datasets"
    "grain"
    "pyarrow"
    "renderers"
    "spmd_types"
    "torch_checkpointing"
    "torch_remat"
  ];
  dependencies = [
    attn-gym
    datasets
    einops
    grain
    pillow
    pyarrow
    renderers
    safetensors
    spmd-types
    tensorboard
    tokenizers
    torch
    torch-checkpointing
    torch-remat
    wandb
  ]
  ++ attn-gym.optional-dependencies.linear;

  pythonImportsCheck = [ "torchtitan" ];

  nativeCheckInputs = [
    expecttest
    flash-linear-attention
    gitMinimal
    pytestCheckHook
    tomli-w
    torchvision
    transformers
    triton
    writableTmpDirAsHomeHook
  ];

  disabledTests = [
    # Require internet access
    "test_list_files"

    # The HF dataset cursor state differs with the (relaxed) datasets version from nixpkgs
    "test_hf_cursor_state_after_restore"

    # Outdated tests: _prepare_multimodal_embeds() missing 2 required keyword-only arguments
    "test_qwen35_always_calls_vision_encoder_twice"

    # AssertionError: assert I == R
    "test_qwen35_vision_projections_are_not_dense_tp_boundaries"

    # Require helion, but it is broken at the moment
    "TestHelionRoPEOverride"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # torch._inductor.exc.InductorError: LoweringException: NotImplementedError: torch.compile on current platform is not supported for CPU.
    "test_lora_forward"
    "TestQwen35MRoPEPositions"

    # RuntimeError: Failed to initialize cpuinfo!
    "test_compute_logprobs_entropy_with_masked_logits"
    "test_export_dtype_is_applied_without_losing_the_ema"
    "test_upcast_queries_and_keys_use_value_dtype"
  ];

  disabledTestPaths = [
    # Require the RL dependencies (torchmonarch, torchstore, vllm...)
    "tests/rl"

    # Require a GPU
    "tests/unit_tests/gpu"

    # Require a torchao nightly
    "tests/unit_tests/cpu/quantization"

    # Require internet access
    "tests/unit_tests/cpu/components/test_tokenizer.py"
  ];

  meta = {
    description = "PyTorch native platform for training generative AI models";
    changelog = "https://github.com/pytorch/torchtitan/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/pytorch/torchtitan";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
