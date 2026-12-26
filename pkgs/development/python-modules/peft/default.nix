{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  stdenv,

  # build-system
  setuptools,

  # dependencies
  accelerate,
  huggingface-hub,
  numpy,
  packaging,
  psutil,
  pyyaml,
  safetensors,
  torch,
  tqdm,
  transformers,

  # tests
  datasets,
  diffusers,
  parameterized,
  pytest-cov-stub,
  pytest-xdist,
  pytestCheckHook,
  scikit-learn,
  scipy,
  torchvision,
}:

buildPythonPackage (finalAttrs: {
  pname = "peft";
  version = "0.22.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "peft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-F+k4fGRXkr0JOjF9XEEAN5tYRx1V3gCmTSkObx+Lcjg=";
  };

  build-system = [ setuptools ];

  dependencies = [
    accelerate
    huggingface-hub
    numpy
    packaging
    psutil
    pyyaml
    safetensors
    torch
    tqdm
    transformers
  ];

  pythonImportsCheck = [ "peft" ];

  nativeCheckInputs = [
    datasets
    diffusers
    parameterized
    pytest-cov-stub
    pytest-xdist
    pytestCheckHook
    scikit-learn
    scipy
    torchvision
  ];

  enabledTestPaths = [ "tests" ];

  disabledTests =
    lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
      # RuntimeError: Failed to initialize cpuinfo!
      "test_randlora_dtypes"
      "test_shira_dtypes"
      "test_vblora_dtypes"
      "test_vera_dtypes"
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      # These tests fail when MPS devices are detected
      "gpu"
      "test_save_load"
      "test_resume_training_model_with_topk_weights"
    ]
    ++ [
      # Require internet access to download models
      "TestMissLoraConversion"
      "TestPacaLoraConversion"
      "TestShadowBackboneVariants"
      "TestShadowCausalLM"
      "TestShadowFsdpStateDict"
      "TestShadowKVCache"
      "test_add_lora_to_mixtral_v5_works"
      "test_classifier_head_trainable_by_default"
      "test_convert_float16_dtype"
      "test_convert_model_with_modules_to_save"
      "test_convert_model_with_trainable_bias_raises"
      "test_converted_lora_approximates_original_adapter"
      "test_converted_lora_to_lora_works_and_warns"
      "test_converted_lora_with_multiple_adapters"
      "test_converting_transformers_model_works"
      "test_dynamic_rank_1_lora_config"
      "test_dynamic_rank_lora_config"
      "test_fixed_rank_0_raises"
      "test_fixed_rank_lora_config"
      "test_lora_intruders_embedding"
      "test_lora_intruders_linear"
      "test_lora_intruders_linear_bf16_no_autocast"
      "test_lora_intruders_lowrank_matches_full_svd"
      "test_mixtral_save_load_roundtrip"
      "test_mixtral_v4_lora_weight_conversion_peft_model_from_pretrained"
      "test_mixtral_v4_lora_weight_conversion_peft_model_load_adapter"
      "test_mixtral_v4_lora_weight_conversion_transformers_load_adapter"
      "test_model_without_peft_config"
      "test_no_peft_layer_raises"
      "test_non_lora_intruders_linear_raises"
      "test_peft_model_but_no_support_raises"
      "test_prompt_learning_model_raises"
      "test_qwen2_5_vl_works"
      "test_qwen3_moe_all_linear_target_modules_works"
      "test_qwen3_moe_partial_fusion_raises"
      "test_qwen3_moe_regex_target_modules_save_load_roundtrip"
      "test_qwen3_moe_regex_target_modules_works"
      "test_qwen3_moe_single_attention_regex_target_modules_works"
      "test_qwen3_moe_works"
      "test_qwen_v4_lora_weight_conversion_peft_model_from_pretrained"
      "test_rank_higher_than_weight_dim_raises"
      "test_save_as_lora"
      "test_targeted_modules_identical"
      "test_targeted_modules_identical_target_modules_str"
      "test_threshold_wrong_value_raises"
      "test_unload_shadow_is_a_classifier"
      "test_with_torch_compile"
      "test_with_tqdm_works"
    ];

  disabledTestPaths = [
    # ValueError: Can't find 'adapter_config.json'
    "tests/test_config.py"

    # Require internet access to download models or datasets
    "tests/test_adaption_prompt.py"
    "tests/test_arrow.py"
    "tests/test_auto.py"
    "tests/test_boft.py"
    "tests/test_cartridge.py"
    "tests/test_cpt.py"
    "tests/test_custom_models.py"
    "tests/test_decoder_models.py"
    "tests/test_encoder_decoder_models.py"
    "tests/test_feature_extraction_models.py"
    "tests/test_helpers.py"
    "tests/test_hub_features.py"
    "tests/test_incremental_pca.py"
    "tests/test_initialization.py"
    "tests/test_lora_variants.py"
    "tests/test_low_level_api.py"
    "tests/test_mixed.py"
    "tests/test_multitask_prompt_tuning.py"
    "tests/test_other.py"
    "tests/test_poly.py"
    "tests/test_seq_classifier.py"
    "tests/test_stablediffusion.py"
    "tests/test_supertuning.py"
    "tests/test_target_parameters.py"
    "tests/test_token_classification_qa.py"
    "tests/test_trainable_tokens.py"
    "tests/test_tuners_utils.py"
    "tests/test_vision_models.py"
    "tests/test_xlora.py"
  ];

  meta = {
    homepage = "https://github.com/huggingface/peft";
    description = "State-of-the art parameter-efficient fine tuning";
    changelog = "https://github.com/huggingface/peft/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ bcdarwin ];
  };
})
