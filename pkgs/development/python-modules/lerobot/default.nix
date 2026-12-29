{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  cmake,
  setuptools,

  # dependencies
  draccus,
  einops,
  filelock,
  fsspec,
  gymnasium,
  huggingface-hub,
  numpy,
  opencv-python-headless,
  packaging,
  pillow,
  requests,
  safetensors,
  termcolor,
  torch,
  torchcodec,
  torchvision,
  tqdm,

  # tests
  av,
  datasets,
  pytestCheckHook,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "lerobot";
  version = "0.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "lerobot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-C2PFbB+doULt56ZqXSMYoy+cQjEvpCwSGMtpLsXSU18=";
  };

  patches = [
    # PyAV>=18 removed the option/descriptor API (https://github.com/PyAV-Org/PyAV/commit/08d9f504d4)
    # Codec option validation becomes a no-op, and codec availability is checked with get_codec().
    ./pyav-0-18-compat.patch
  ];

  build-system = [
    cmake
    setuptools
  ];
  dontUseCmakeConfigure = true;

  dependencies = [
    cmake
    draccus
    einops
    filelock
    fsspec
    gymnasium
    huggingface-hub
    numpy
    opencv-python-headless
    packaging
    pillow
    requests
    safetensors
    setuptools
    termcolor
    torch
    torchcodec
    torchvision
    tqdm
  ];

  pythonImportsCheck = [ "lerobot" ];

  nativeCheckInputs = [
    av
    datasets
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  disabledTests = [
    # Requires internet access
    "test_act_backbone_lr"
    "test_backward_compatibility"
    "test_convert_image_to_video_dataset"
    "test_convert_image_to_video_dataset_subset_episodes"
    "test_factory"
    "test_make_env_from_hub_async"
    "test_make_env_from_hub_with_trust"
    "test_policy_defaults"
    "test_save_and_load_pretrained"
    "test_save_pretrained_sharded_artifact"
    "test_save_pretrained_single_file_artifact"
    "test_sharded_load_gives_the_policy_hook_the_whole_checkpoint_once"
    "test_sharded_load_keeps_the_hook_strictness_for_shape_mismatches"
    "test_sharded_load_satisfies_a_hook_that_checks_completeness"
    "test_sharded_load_without_a_hook_streams_the_shards"

    # Hang indefinitely
    "test_aggregate_datasets"
    "test_aggregate_with_low_threshold"

    # RuntimeError: SingleStreamDecoder, /build/source/src/torchcodec/_core/SingleStreamDecoder.cpp:80,
    # Failed to open input buffer: Invalid data found when processing input
    "TestVideoDecoderCacheBounded"

    # ValueError: pix_fmt='yuv420p' is not supported by codec 'h264_vaapi'; supported pixel formats: ['vaapi']
    "test_vaapi_options"

    # [Errno 1094995529] Invalid data found when processing input: '/build/source/tests/artifacts/encoded_videos/clip_4frames.mp4'
    "test_depth_encoder_config_sets_is_depth_map_true"
    "test_geometry_preserved"
    "test_merges_encoder_config_as_video_prefixed_entries"
    "test_reencode_video"
    "test_reencode_video_trim_window"
    "test_returns_all_stream_fields"
    # PyAV cannot open the generated .ffconcat manifest for the encoded_videos
    # fixtures: [Errno 1094995529] Invalid data found when processing input
    "test_special_characters_in_paths"
    "test_stream_copy_declines_open_gop_keyframes"
    "test_stream_derived_keys_take_precedence_over_config"
    "test_three_clips_frame_count"
    "test_two_clips_frame_count"

    # Codec option validation is a no-op without PyAV's descriptor API (see postPatch)
    # Failed: DID NOT RAISE ValueError
    "test_bool_on_numeric_option_raises"
    "test_libsvtav1_crf_out_of_range_raises"
    "test_libsvtav1_crf_rejects_python_float"
    "test_libsvtav1_extra_crf_rejects_float"
    "test_libsvtav1_extra_crf_rejects_fractional_string"
    "test_libsvtav1_preset_out_of_range_raises"
    "test_non_numeric_string_on_numeric_option_raises"
    "test_numeric_out_of_range_raises"
    "test_numeric_string_out_of_range_raises"
    "test_validate_is_rerunnable"

    # RuntimeError: --docker=true builds simulator images from a LeRobot source checkout
    "test_docker_launch_builds_a_local_envhub_directory"
    "test_docker_launch_builds_the_repository_image_first"
    "test_docker_launch_selects_backend_from_overridden_config"
    "test_docker_launch_serves_an_envhub_repository"

    # RuntimeError: OpenCVCamera(/build/source/tests/artifacts/cameras/image_480x270.png) read failed
    "test_async_read"
    "test_color_mode_conversion"
    "test_fourcc_with_camera"
    "test_read"
    "test_rotation"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # RuntimeError: Failed to initialize cpuinfo!
    "test_complementary_data_float_dtype_conversion"
    "test_float_dtype_conversion"
    "test_float_dtype_with_mixed_tensors"

    # AssertionError: assert 'f7566ea964d1...371ef6c23b64f' == 'c17e47af68a8...095018561ae9e'
    "test_groot_n1_7_eval_image_transform_matches_oss_reference"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # gRPC fails to connect on loopback in sandbox despite __darwinAllowLocalNetworking
    "test_end_to_end_interactions_flow"
    "test_end_to_end_parameters_flow"
    "test_end_to_end_transitions_flow"
  ];

  disabledTestPaths = [
    # Require internet access
    # httpx.ConnectError: [Errno -3] Temporary failure in name resolution
    "tests/policies/test_relative_actions.py"

    # Sometimes hang forever
    "tests/policies/rtc/test_modeling_rtc.py"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Making AI for Robotics more accessible with end-to-end learning";
    homepage = "https://github.com/huggingface/lerobot";
    changelog = "https://github.com/huggingface/lerobot/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
