{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  cmake,
  ninja,
  numpy,
  pybind11,
  setuptools,
  setuptools-scm,
  torch,

  # dependencies
  cloudpickle,
  hoptorch,
  packaging,
  pyvers,
  tensordict,

  # optional-dependencies
  # atari
  gymnasium,
  # brax
  brax,
  jax,
  # checkpointing
  torchsnapshot,
  # dm-control
  dm-control,
  # gym-continuous
  mujoco,
  # llm
  accelerate,
  datasets,
  einops,
  immutabledict,
  langdetect,
  nltk,
  playwright,
  protobuf,
  safetensors,
  sentencepiece,
  transformers,
  vllm,
  # marl
  pettingzoo,
  vmas,
  # offline-data
  h5py,
  huggingface-hub,
  minari,
  pandas,
  pillow,
  pyarrow,
  requests,
  scikit-learn,
  torchvision,
  tqdm,
  # rendering
  moviepy,
  # utils
  git,
  hydra-core,
  tensorboard,
  wandb,

  # tests
  imageio,
  pytest-rerunfailures,
  pytest-xdist,
  pytestCheckHook,
  pyyaml,
  scipy,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "torchrl";
  version = "0.15.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytorch";
    repo = "rl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AxnTz+Z2aChf5d2Sh5cCfzl0hVs/HJnvorQpdkl0nQ0=";
  };

  patches = [
    # Backport Minari/OpenX allow_pickle support for tensordict 0.16:
    # https://github.com/pytorch/rl/pull/4841
    # https://github.com/pytorch/rl/pull/4851
    ./tensordict-0.16.patch
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "pybind11[global]" "pybind11"
  '';

  build-system = [
    cmake
    ninja
    numpy
    pybind11
    setuptools
    setuptools-scm
    torch
  ];
  dontUseCmakeConfigure = true;

  pythonRelaxDeps = [
    # https://github.com/pytorch/rl/pull/4897
    "tensordict"
  ];
  dependencies = [
    cloudpickle
    hoptorch
    numpy
    packaging
    pyvers
    tensordict
    torch
  ];

  optional-dependencies = {
    atari = [
      gymnasium
    ]
    ++ gymnasium.optional-dependencies.atari;
    brax = [
      brax
      jax
    ];
    checkpointing = [ torchsnapshot ];
    dm-control = [ dm-control ];
    gym-continuous = [
      gymnasium
      mujoco
    ];
    llm = [
      accelerate
      datasets
      einops
      immutabledict
      langdetect
      nltk
      playwright
      protobuf
      safetensors
      sentencepiece
      transformers
      vllm
    ];
    marl = [
      # dm-meltingpot (unpackaged)
      pettingzoo
      vmas
    ];
    offline-data = [
      datasets
      h5py
      huggingface-hub
      minari
      pandas
      pillow
      pyarrow
      requests
      scikit-learn
      torchvision
      tqdm
    ];
    open-spiel = [
      # open-spiel (unpackaged)
    ];
    procgen = [
      # procgen (unpackaged)
    ];
    rendering = [ moviepy ];
    utils = [
      git
      hydra-core
      # hydra-submitit-launcher (unpackaged)
      tensorboard
      tqdm
      wandb
    ];
  };

  # torchrl needs to create a folder to store datasets
  preBuild = ''
    export D4RL_DATASET_DIR=$(mktemp -d)
  '';

  pythonImportsCheck = [ "torchrl" ];

  # We have to delete the source because otherwise it is used instead of the installed package.
  preCheck = ''
    rm -rf torchrl

    export XDG_RUNTIME_DIR=$(mktemp -d)
  '';

  pytestFlags = [
    # Tests memory consumption grows significantly with the number of parallel processes
    # -> Limit the number of parallel jobs to prevent OOMing
    "--maxprocesses=16"

    # Some tests are flaky when ran with pytest-xdist. Give them 2 more chances to succeed.
    "--reruns=3"
    "--reruns-delay=1"
  ];

  nativeCheckInputs = [
    gymnasium
    h5py
    hydra-core
    imageio
    pytest-rerunfailures
    pytest-xdist
    pytestCheckHook
    pyyaml
    scipy
    torchvision
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.atari
  ++ finalAttrs.passthru.optional-dependencies.gym-continuous
  ++ finalAttrs.passthru.optional-dependencies.llm
  ++ finalAttrs.passthru.optional-dependencies.rendering;

  disabledTests = [
    # mujoco.FatalError: an OpenGL platform library has not been loaded into this process, this most
    # likely means that a valid OpenGL context has not been created before mjr_makeContext was
    # called
    "test_from_pixels_spec_and_rollout"
    "test_render_every"
    "test_vecenvs_env"

    # Hang forever
    "test_pixels_only_drops_observation_key"
    "test_render_method"

    # Require network
    "test_create_or_load_dataset"
    "test_from_text_env_tokenizer"
    "test_from_text_env_tokenizer_catframes"
    "test_from_text_rb_slicesampler"
    "test_generate"
    "test_get_dataloader"
    "test_get_scores"
    "test_preproc_data"
    "test_prompt_tensordict_tokenizer"
    "test_reward_model"
    "test_tensordict_tokenizer"
    "test_transform_compose"
    "test_transform_model"
    "test_transform_no_env"
    "test_transform_rb"

    # ray.exceptions.RuntimeEnvSetupError: Failed to set up runtime environment
    "TestRayCollector"

    # AttributeError: module 'ray.internal' has no attribute 'free'
    "test_ray_collector_stats"

    # torchrl is incompatible with gymnasium>=1.0
    # https://github.com/pytorch/rl/discussions/2483
    "test_resetting_strategies"
    "test_torchrl_to_gym"
    "test_vecenvs_nan"

    # gym.error.VersionNotFound: Environment version `v5` for environment `HalfCheetah` doesn't exist.
    "test_collector_run"
    "test_transform_inverse"

    # OSError: Unable to synchronously create file (unable to truncate a file which is already open)
    "test_multi_env"
    "test_simple_env"

    # ImportWarning: Ignoring non-library in plugin directory:
    # /nix/store/cy8vwf1dacp3xfwnp9v6a1sz8bic8ylx-python3.12-mujoco-3.3.2/lib/python3.12/site-packages/mujoco/plugin/libmujoco.so.3.3.2
    "test_auto_register"
    "test_info_dict_reader"

    # ValueError: Can't write images with one color channel.
    "test_log_video"

    # Those tests require the ALE environments (provided by unpackaged shimmy)
    "test_collector_env_reset"
    "test_gym"
    "test_gym_fake_td"
    "test_recorder"
    "test_recorder_load"
    "test_rollout"
    "test_parallel_trans_env_check"
    "test_serial_trans_env_check"
    "test_single_trans_env_check"
    "test_td_creation_from_spec"
    "test_trans_parallel_env_check"
    "test_trans_serial_env_check"
    "test_transform_env"

    # nondeterministic
    "test_distributed_collector_updatepolicy"
    "test_timeit"

    # AssertionError: assert tensor(7.6068e-06) > 1e-05
    "test_ddpg_prioritized_weights"

    # On a 24 threads system
    # assert torch.get_num_threads() == max(1, init_threads - 3)
    # AssertionError: assert 23 == 21
    "test_auto_num_threads"

    # Flaky (hangs indefinitely on some CPUs)
    "test_gae_multidim"
    "test_gae_param_as_tensor"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Flaky
    # AssertionError: assert tensor([51.]) == ((5 * 11) + 2)
    "test_vecnorm_parallel_auto"
  ];

  disabledTestPaths = [
    # ERROR collecting test/smoke_test.py
    # import file mismatch:
    # imported module 'smoke_test' has this __file__ attribute:
    #   /build/source/test/llm/smoke_test.py
    # which is not the same as the test file we want to collect:
    #   /build/source/test/smoke_test.py
    "test/llm"

    # Hang indefinitely on some CPUs
    "test/services/test_services.py"
    "test/envs/test_special.py::TestAsyncEnvPool::test_recv_timeout_bounds_whole_call"

    # AssertionError: Test timed out (most tests in this class)
    "test/test_configs.py::TestHydraParsing"

    # AssertionError: Traceback (most recent call last)
    "test/objectives/test_dreamer_v3.py::test_dreamer_v3_checkpoint_resume_processes"

    # AssertionError: Tensor-likes are not equal!
    "test/modules/test_dreamer_components.py::TestDreamerV3Components::test_discrete_actor[cpu-autocast]"

    # ValueError: Hugging Face could not decode row 0: Needed to copy 1 chunks with 1 nulls, but
    # zero_copy_only was True
    "test/libs/test_datasets.py::TestHuggingFaceDatasetAdapter::test_nullable_array_features"

    # AssertionError: Tensor-likes are not close!
    "test/libs/test_mujoco.py::TestMujoco::test_menagerie_task_keyframes_reward_and_termination"

    # ValueError: Hugging Face could not decode row 0: Needed to copy 1 chunks with 1 nulls, but
    # zero_copy_only was True
    "test/libs/test_datasets.py::TestHuggingFaceDatasetAdapter::test_nullable_array_features"

    # AssertionError: Tensor-likes are not close!
    "test/libs/test_mujoco.py::TestMujoco::test_menagerie_task_keyframes_reward_and_termination"

    # OSError: We couldn't connect to 'https://huggingface.co' to load the files,...
    "test/transforms/test_key_transforms.py::TestTokenizer::test_single_string_attention_mask_padding"
    "test/transforms/test_key_transforms.py::TestTokenizer::test_single_string_without_attention_mask"

    # ray.exceptions.GetTimeoutError: Get timed out: some object(s) not ready
    # (in other words, a sandbox issue)
    "test/services/test_python_executor_service.py::TestPythonExecutorService::test_service_execution"

    # Flaky: ray.exceptions.OutOfMemoryError: worker(s) were killed due to the node running low
    # on memory (depends on the load of the build machine)
    "test/services/test_python_executor_service.py::TestPythonExecutorService::test_multiple_executions"
    "test/test_inference_server.py::TestRayTransport"
    "test/test_loggers.py::TestRayLogger::test_csv_logger_returns_ray_logger"

    # Very slow, timing out under load
    "test/test_distributed.py::TestSyncCollector"

    # torch._dynamo.exc.FailOnRecompileLimitHit: Hard failure due to fullgraph=True
    "test/transforms/test_observation_transforms.py::TestObservationNorm::test_compile_fullgraph[True]"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Flaky: ray.exceptions.OutOfMemoryError due to memory pressure on the build machine
    "test/rb/test_rb_distributed.py::TestRayRB"
    "test/test_loggers.py::TestRayLogger"
    "test/services/test_python_executor_service.py::TestPythonInterpreterWithService::test_interpreter_execution_with_service"

    # Flaky process, distributed, and synchronization tests
    "test/collectors/test_evaluator.py::TestEvaluatorProcessBackendAsMultiCollector::test_process_backend_async_eval"
    "test/envs/test_auto_reset.py::TestNonTensorEnv::test_parallel_large_non_tensor_does_not_deadlock"
    "test/rb/test_rb_core.py::TestReplayBufferExport::test_shared_buffer_blocks_producer_process"
    "test/test_collectors.py::TestCollectorGeneric::test_multiprocess_shutdown_is_bounded_and_idempotent"
    "test/test_distributed.py::TestDistributedCollector::test_collector_shutdown_clears_python_processes"
    "test/test_distributed.py::TestDistributedCollector::test_distributed_collector_class"
    "test/test_inference_server.py::TestAsyncBatchedCollector::test_cpu_affinity[1-True]"
    "test/test_loggers.py::TestProcessLogger::test_owner_clients_fifo_video_and_errors"

    # Flaky: torch.compile with fullgraph=True found no compiled frames
    "test/transforms/test_observation_transforms.py::TestObservationNorm::test_compile_fullgraph[False]"

    # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
    # RuntimeError: Failed to initialize cpuinfo!
    "test/modules/test_actor.py::TestDiffusionActor::test_reduced_precision_schedule"
    "test/modules/test_actor.py::TestDiffusionActor::test_timestep_dtype_resolution"
    "test/objectives/test_dreamer_v3.py::TestDreamerV3::test_dreamer_v3_two_hot_decode_half_precision_computes_in_float32"
    "test/objectives/test_loss_module.py::TestBuffer::test_module_cast"
    "test/objectives/test_loss_module.py::test_shared_params"
    "test/test_specs.py::TestComposite::"
    "test/test_specs.py::TestRanges::test_ndbounded"
    "test/transforms/test_observation_transforms.py::TestNextObservationDelta::test_collector_compressed"
    "test/transforms/test_observation_transforms.py::TestNextObservationDelta::test_compose_with_downstream_transform"
    "test/transforms/test_observation_transforms.py::TestNextObservationDelta::test_env_rollout_hook_fires"
    "test/transforms/test_observation_transforms.py::TestNextObservationDelta::test_env_rollout_nonstop_hook_fires"
    "test/transforms/test_observation_transforms.py::TestNextObservationDelta::test_multi_in_keys_explicit"
    "test/transforms/test_observation_transforms.py::TestNextObservationDelta::test_reset_between_steps"
    "test/transforms/test_observation_transforms.py::TestNextObservationDeltaForward::test_drop_delta_false_keeps_key"
    "test/transforms/test_observation_transforms.py::TestNextObservationDeltaForward::test_end_to_end_env_to_rb"
    "test/transforms/test_observation_transforms.py::TestNextObservationDeltaForward::test_no_boundary_nan"
    "test/transforms/test_observation_transforms.py::TestNextObservationDeltaForward::test_restore_dtype_explicit"
    "test/transforms/test_observation_transforms.py::TestNextObservationDeltaForward::test_round_trip_basic"
  ];

  meta = {
    description = "Modular, primitive-first, python-first PyTorch library for Reinforcement Learning";
    homepage = "https://github.com/pytorch/rl";
    changelog = "https://github.com/pytorch/rl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
