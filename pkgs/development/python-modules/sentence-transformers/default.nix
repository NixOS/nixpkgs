{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  setuptools,

  # dependencies
  huggingface-hub,
  numpy,
  scikit-learn,
  scipy,
  # tokenizers 1.x compatibility: https://github.com/huggingface/transformers/pull/49764
  tokenizers_0,
  torch,
  tqdm,
  transformers,
  typing-extensions,

  # optional-dependencies
  # image
  # train
  accelerate,
  datasets,
  # onnx
  optimum-onnx,

  # tests
  pytestCheckHook,
  pytest-cov-stub,
}:

buildPythonPackage (finalAttrs: {
  pname = "sentence-transformers";
  version = "6.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "sentence-transformers";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZIHXwRytsIj6XMGLAdvg3Hdn7qkR1/MidE7On19kSW0=";
  };

  patches = [
    # Fix tests with newer Transformers and kernels:
    # https://github.com/huggingface/sentence-transformers/pull/4589
    (fetchpatch {
      name = "kernels-0.19-test-compat.patch";
      url = "https://github.com/huggingface/sentence-transformers/commit/7fac1b80e3395d53c7f1f8c094b094cede1f75b2.patch?full_index=1";
      hash = "sha256-gJURnNXfMN78KkBDc6Cgax+kvrxmVK1/7TDYjwIEqJE=";
    })
  ];

  build-system = [ setuptools ];

  dependencies = [
    huggingface-hub
    numpy
    scikit-learn
    scipy
    tokenizers_0
    torch
    tqdm
    transformers
    typing-extensions
  ];

  optional-dependencies = {
    image = transformers.optional-dependencies.vision;
    inherit (transformers.optional-dependencies)
      audio
      video
      kernels
      ;
    train = [
      accelerate
      datasets
    ];
    # merge = [ mergekit ];
    onnx = [ optimum-onnx ] ++ optimum-onnx.optional-dependencies.onnxruntime;
    # onnx-gpu = [ optimum-onnx ] ++ optimum-onnx.optional-dependencies.onnxruntime-gpu;
    # openvino = [ optimum-intel ] ++ optimum-intel.optional-dependencies.openvino;
  };

  nativeCheckInputs = [
    pytest-cov-stub
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "sentence_transformers" ];

  disabledTests = [
    # Tests require network access
    "test_LabelAccuracyEvaluator"
    "test_ParaphraseMiningEvaluator"
    "test_TripletEvaluator"
    "test_all_models_enable_loaded_backbone_defaults"
    "test_backbone_settings_pass_through_model_kwargs"
    "test_binary_classification_evaluator_csv_columns_are_aligned"
    "test_cached_loss_behind_wrappers_matches_non_cached"
    "test_cmnrl_same_grad"
    "test_csv_output_has_one_line_per_row"
    "test_default_weights_when_none"
    "test_dense_load_and_save_in_other_precisions"
    "test_dimension_exceeds_model_dimension_raises_error"
    "test_dimensions_sorted_descending"
    "test_embedding_similarity_evaluator_csv_columns_are_aligned"
    "test_embedding_similarity_evaluator_precisions"
    "test_empty_matryoshka_dims_raises_error"
    "test_encode_document_with_lambda_pooling"
    "test_encode_document_with_pooling_kwarg"
    "test_encode_document_with_pooling_shrinks_token_counts"
    "test_explicit_score_functions_survive_reuse"
    "test_forward"
    "test_hf_tokenizer_preprocess_returns_token_id_lists"
    "test_initialization_with_embedding_dim"
    "test_initialization_with_embedding_weights"
    "test_loaded_model_kernel_settings_are_runtime_only"
    "test_loading_model2vec"
    "test_matryoshka_on_a_real_model"
    "test_metrics_are_independent_of_corpus_chunk_size"
    "test_mine_hard_negatives_with_prompt"
    "test_mismatched_pairs_still_count_as_wrong"
    "test_model_card_base"
    "test_model_card_renders_query_and_document_lengths"
    "test_model_card_reuse"
    "test_model_config_routes_backbone_maxsim_and_ward_without_mutating_inputs"
    "test_model_dimension_not_in_dims_warns"
    "test_model_kwargs_can_disable_backbone_with_top_level_config"
    "test_mse_loss_matryoshka"
    "test_nanobeir_evaluator"
    "test_negative_dimension_raises_error"
    "test_pairwise_angle_sim_even_and_odd_sparse_embeddings"
    "test_paraphrase_mining"
    "test_pipeline_and_per_call_pooling_keep_pooler_configuration"
    "test_pooling_encode_and_saved_pipeline"
    "test_pooling_pools_queries_when_opted_in"
    "test_pooling_prompt_attention_mask_respects_include_prompt"
    "test_pooling_prompt_exclusion_is_idempotent"
    "test_pooling_respects_include_prompt"
    "test_pooling_skips_queries"
    "test_pretrained_model"
    "test_real_query_token_slice_with_query_expansion"
    "test_real_query_token_slice_with_query_prompt"
    "test_repeated_sentences_count_as_correct_matches"
    "test_reranking_evaluator_string_documents"
    "test_reused_evaluator_follows_the_model_similarity"
    "test_router_as_middle_module"
    "test_router_backwards_compatibility"
    "test_router_encode"
    "test_router_load_with_config"
    "test_router_save_load"
    "test_router_save_load_with_custom_default_route"
    "test_router_save_load_with_multiple_modules_per_route"
    "test_router_save_load_without_default_route"
    "test_router_with_trainer"
    "test_router_with_trainer_without_router_mapping"
    "test_save_and_load"
    "test_self_pairs_are_excluded_when_guide_scores_tie"
    "test_simple"
    "test_simple_encode"
    "test_sparse_cosent_loss_default_matches_explicit_pairwise"
    "test_stacked_modifiers_fp16_padding_has_finite_gradients"
    "test_stacked_modifiers_match_encoding"
    "test_token_pooling_on_a_real_model"
    "test_tokenize"
    "test_train_stsb"
    "test_trainer"
    "test_trainer_invalid_column_names"
    "test_trainer_multi_dataset_errors"
    "test_triplet_evaluator_csv_columns_are_aligned"
    "test_triplet_evaluator_main_similarity_function_is_evaluated"
    "test_unsupported_modality"
    "test_valid_initialization_no_warnings"
    "test_valid_initialization_with_weights"
    "test_validation_uses_untruncated_dimension"
    "test_ward_model_inheritance_and_pooler_overrides"
    "test_ward_model_settings_configure_existing_pooler_once"
    "test_weights_length_mismatch_raises_error"
    "test_zero_dimension_raises_error"

    # Assertion error: Sparse operations take too long
    # (namely, load-sensitive test)
    "test_performance_with_large_vectors"

    # NameError: name 'ParallelismConfig' is not defined
    "test_hf_argument_parser"
    "test_hf_argument_parser_incorrect_string_arguments"

    # `datasets` still imports `torchvision.io.VideoReader`, removed in torchvision 0.27
    "test_formatted_train_dataset_raises_clear_error"
    "test_max_list_length_truncates_tensor_labels_in_step"

    # AssertionError: Tensor-likes are not close!
    "test_word_embeddings_encode_empty_tokens_batch_invariance"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
    # RuntimeError: Failed to initialize cpuinfo!
    "test_batch_triplet_losses_keep_finite_loss_and_gradients"
    "test_cosent_low_precision_scores_use_float32_reduction"
    "test_hierarchical_batched_normalization_without_pooling"
    "test_hierarchical_normalization_without_merging"
    "test_hierarchical_normalization_zero_centroid"
    "test_hps_collapses_spurious_ties"
    "test_load_model2vec_mapping_and_weights"
    "test_load_model2vec_small_weights"
    "test_low_precision_scores_match_float32_reference"
    "test_model_dtypes"
    "test_normalize_sparse_embeddings_backward"
    "test_normalize_sparse_embeddings_half_precision"
    "test_normalize_sparse_embeddings_preserves_dtype"
    "test_pairwise_scores_are_float32_for_low_precision_inputs"
    "test_pooling_long_sequences_preserve_precision"
    "test_pooling_mean_external_normalizer_dtype"
    "test_pooling_supports_low_precision_dtypes"
    "test_pooling_weightedmean_low_precision"
    "test_scalar_quantize_float16_tensor"
    "test_scores_are_float32_for_low_precision_inputs"
    "test_semantic_search_cos_sim_matches_generic_score_function"
    "test_triplet_distance_matches_full_precision"
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isAarch64) [
    # These sparse tests also time out, on x86_64-darwin.
    "sim_sparse"
  ];

  disabledTestPaths = [
    # Tests require network access
    "tests/base/modules/"
    "tests/base/test_model.py"
    "tests/base/test_model_card.py"
    "tests/base/test_model_type_subclass.py"
    "tests/cross_encoder/evaluation/test_reranking.py"
    "tests/cross_encoder/losses/test_cached_multiple_negatives_ranking.py"
    "tests/cross_encoder/losses/test_misc.py"
    "tests/cross_encoder/test_model.py"
    "tests/cross_encoder/test_model_card.py"
    "tests/cross_encoder/test_train_stsb.py"
    # Split from test_evaluators.py; mve_bert_tiny_model requires network access
    "tests/multi_vector_encoder/evaluation/test_distillation.py"
    "tests/multi_vector_encoder/evaluation/test_information_retrieval.py"
    "tests/multi_vector_encoder/evaluation/test_nano_beir.py"
    "tests/multi_vector_encoder/evaluation/test_reranking.py"
    "tests/multi_vector_encoder/evaluation/test_triplet.py"
    "tests/multi_vector_encoder/test_model.py"
    "tests/multi_vector_encoder/test_multi_process.py"
    "tests/sentence_transformer/evaluation/test_binary_classification_evaluator.py"
    "tests/sentence_transformer/losses/test_adaptive_layer.py"
    "tests/sentence_transformer/losses/test_cached_gist_embed.py"
    "tests/sentence_transformer/losses/test_cached_mnsrl.py"
    "tests/sentence_transformer/losses/test_cmnrl.py"
    "tests/sentence_transformer/losses/test_denoising_auto_encoder.py"
    "tests/sentence_transformer/losses/test_embed_distill.py"
    "tests/sentence_transformer/losses/test_gradcache.py"
    "tests/sentence_transformer/losses/test_mega_batch_margin.py"
    "tests/sentence_transformer/losses/test_merged_forward.py"
    "tests/sentence_transformer/test_compute_embeddings.py"
    "tests/sentence_transformer/test_model.py"
    "tests/sentence_transformer/test_model_card.py"
    "tests/sentence_transformer/test_model_card_data.py"
    "tests/sparse_encoder/losses/test_cached_splade.py"
    "tests/sparse_encoder/losses/test_merged_forward.py"
    "tests/sparse_encoder/losses/test_sparse_distill_kl_div.py"
    "tests/sparse_encoder/modules/test_csr.py"
    "tests/sparse_encoder/modules/test_sparse_static_embedding.py"
    "tests/sparse_encoder/test_model.py"
    "tests/sparse_encoder/test_model_card.py"
    "tests/sparse_encoder/test_opensearch_models.py"
    "tests/sparse_encoder/test_pretrained.py"
    "tests/util/test_hard_negatives.py"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Distributed tests can't bind to localhost in the sandbox:
    # PermissionError: [Errno 1] Operation not permitted
    # RuntimeError: Cannot resolve 127.0.0.1 to a (local) address
    "tests/base/test_distributed_evaluation.py"
    "tests/base/test_gradcache_distributed.py"
  ];

  meta = {
    description = "Multilingual Sentence & Image Embeddings with BERT";
    homepage = "https://github.com/huggingface/sentence-transformers";
    changelog = "https://github.com/huggingface/sentence-transformers/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
