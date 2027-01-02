{
  lib,
  stdenv,
  fetchFromGitHub,
  pythonAtLeast,

  ## wandb-core
  buildGo127Module,
  gitMinimal,
  writableTmpDirAsHomeHook,
  versionCheckHook,

  ## wandb-symon
  rustPlatform,

  ## parquet-rust-wrapper
  pkg-config,
  pkgsHostTarget,
  cacert,

  ## wandb
  buildPythonPackage,

  # build-system
  hatchling,

  # dependencies
  click,
  opentelemetry-api,
  opentelemetry-exporter-otlp-proto-common,
  opentelemetry-sdk,
  packaging,
  platformdirs,
  protobuf,
  pydantic,
  pyyaml,
  requests,
  setproctitle,
  typing-extensions,
  xxhash,

  # tests
  azure-containerregistry,
  azure-core,
  azure-identity,
  azure-storage-blob,
  bokeh,
  boto3,
  cloudpickle,
  cwsandbox,
  fastapi,
  flask,
  google-cloud-artifact-registry,
  google-cloud-compute,
  google-cloud-storage,
  hypothesis,
  jsonschema,
  kubernetes,
  kubernetes-asyncio,
  looptime,
  matplotlib,
  moto,
  moviepy,
  nbconvert,
  nbformat,
  optuna,
  pandas,
  parameterized,
  pillow,
  plotly,
  pyfakefs,
  pyte,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-mock,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  rdkit,
  responses,
  scikit-learn,
  soundfile,
  sweeps,
  tenacity,
  tomli,
  torch,
  torchvision,
  tqdm,
  uvicorn,
}:

let
  version = "0.32.0";
  src = fetchFromGitHub {
    owner = "wandb";
    repo = "wandb";
    tag = "v${version}";
    hash = "sha256-zmRjI8row+0VblcRhaa543HMRNyYyheVRk4yJH+BnfI=";
  };

  wandb-symon = rustPlatform.buildRustPackage {
    pname = "wandb-symon";
    version = "0.8.1";
    inherit src;

    __structuredAttrs = true;

    sourceRoot = "${src.name}/symon";

    cargoHash = "sha256-3XSGt4RBT1aL6GWfy1OuemeZUcy8I6EWfXgmywRSYBQ=";

    # tests/listener.rs falls back to a TCP listener on loopback
    __darwinAllowLocalNetworking = true;

    checkFlags = [
      # tries to download libtpu wheel from PyPI
      "--skip=tpu_libtpu::tests::test_libtpu_sdk"
    ];

    nativeInstallCheckInputs = [
      versionCheckHook
    ];
    doInstallCheck = true;

    meta = {
      mainProgram = "wandb-symon";
    };
  };

  inherit (stdenv.hostPlatform.extensions) sharedLibrary;
  libRustParquet = "librust_parquet_ffi${sharedLibrary}";

  parquet-rust-wrapper = rustPlatform.buildRustPackage {
    pname = "arrow-rs-wrapper";
    version = "0.1.1";
    inherit src;

    __structuredAttrs = true;

    sourceRoot = "${src.name}/parquet-rust-wrapper";

    cargoHash = "sha256-YlX5uxairWgJx1mNcJK/WKE57Qj5ypFEsUYfsINJw/k=";

    nativeCheckInputs = [
      # The `httpfile` tests serve a local HTTP server, but reqwest's rustls backend refuses to
      # build a client at all without system CA certificates.
      # Its setup hook exports `SSL_CERT_FILE`.
      cacert
      pkg-config
    ];

    buildInputs = [
      pkgsHostTarget.aws-lc
      pkgsHostTarget.zstd
    ];

    # The original build script renames the library:
    # https://github.com/wandb/wandb/blob/v0.26.0/parquet-rust-wrapper/build.sh#L37-L68
    postInstall = ''
      mv $out/lib/libarrow_rs_wrapper${sharedLibrary} $out/lib/${libRustParquet}
    '';

    __darwinAllowLocalNetworking = true;
  };

  wandb-core = buildGo127Module {
    pname = "wandb-core";
    inherit src version;

    __structuredAttrs = true;

    sourceRoot = "${src.name}/core";

    postPatch =
      # hardcode the `wandb-symon` binary path.
      ''
        substituteInPlace internal/monitor/symonresourcemanager.go \
          --replace-fail \
            'cmdPath, err := symonPath()' \
            'cmdPath, err := "${lib.getExe wandb-symon}", error(nil)'
      ''
      # hardcode the `parquet-rust-wrapper` library path.
      + ''
        substituteInPlace internal/runhistoryreader/parquet/ffi/rustarrowreader.go \
          --replace-fail \
            "${libRustParquet}" \
            "${lib.getLib parquet-rust-wrapper}/lib/${libRustParquet}"
      ''
      # Relax the patch-level Go requirement to match nixpkgs.
      + ''
        substituteInPlace go.mod \
          --replace-fail \
            "go 1.27.5" \
            "go 1.27.4"
      '';

    vendorHash = null;

    nativeBuildInputs = [
      gitMinimal
      writableTmpDirAsHomeHook
    ];

    nativeInstallCheckInputs = [
      versionCheckHook
    ];
    doInstallCheck = true;

    checkFlags =
      let
        skippedTests = [
          # gpu sampling crashes in the sandbox
          "TestSystemMonitor_BasicStateTransitions"
          "TestSystemMonitor_RepeatedCalls"
          "TestSystemMonitor_UnexpectedTransitions"
          "TestSystemMonitor_FullCycle"
        ];
      in
      [ "-skip=^${lib.concatStringsSep "$|^" skippedTests}$" ];

    __darwinAllowLocalNetworking = true;

    meta.mainProgram = "wandb-core";
  };
in

buildPythonPackage (finalAttrs: {
  pname = "wandb";
  pyproject = true;

  inherit src version;

  postPatch =
    # Prevent hatch from building wandb-core and arrow-rs-wrapper
    ''
      substituteInPlace hatch_build.py \
        --replace-fail "artifacts.extend(self._build_wandb_core())" "" \
        --replace-fail "artifacts.extend(self._build_arrow_rs_wrapper())" ""
    ''
    # Hard-code the path to the `wandb-core` binary in the code.
    + ''
      substituteInPlace wandb/util.py \
        --replace-fail \
          'bin_path = pathlib.Path(__file__).parent / "bin" / "wandb-core"' \
          'bin_path = pathlib.Path("${lib.getExe wandb-core}")'
    ''
    # Hard-code the path to git in the python code
    + ''
      substituteInPlace wandb/cli/cli.py \
        --replace-fail \
          '["git", "apply",' \
          '["${lib.getExe gitMinimal}", "apply",' \
    '';

  env = {
    # Prevent the install script from trying to build and embed native binaries in the wheel.
    # Their paths have been patched accordingly in the `wandb-core` and `wandb` source codes.
    # https://github.com/wandb/wandb/blob/v0.18.5/hatch_build.py#L37-L47
    WANDB_BUILD_SKIP_WANDB_SYMON = true;
    WANDB_BUILD_SKIP_ORJSON = true;
    WANDB_BUILD_UNIVERSAL = true;
  };

  build-system = [
    hatchling
  ];

  pythonRemoveDeps = [
    # Only lazily imported for CES EvalTable logging, and not packaged in nixpkgs
    "cwevals"
  ];
  dependencies = [
    click
    opentelemetry-api
    opentelemetry-exporter-otlp-proto-common
    opentelemetry-sdk
    packaging
    platformdirs
    protobuf
    pydantic
    pyyaml
    requests
    setproctitle
    typing-extensions
    xxhash
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    azure-containerregistry
    azure-core
    azure-identity
    azure-storage-blob
    bokeh
    boto3
    cloudpickle
    cwsandbox
    fastapi
    flask
    gitMinimal
    google-cloud-artifact-registry
    google-cloud-compute
    google-cloud-storage
    hypothesis
    jsonschema
    kubernetes
    kubernetes-asyncio
    looptime
    matplotlib
    moto
    moviepy
    nbconvert
    nbformat
    optuna
    pandas
    parameterized
    pillow
    plotly
    pyfakefs
    pyte
    pytest-asyncio
    pytest-cov-stub
    pytest-mock
    pytest-timeout
    pytest-xdist
    pytestCheckHook
    rdkit
    responses
    scikit-learn
    soundfile
    sweeps
    tenacity
    tomli
    torch
    torchvision
    tqdm
    uvicorn
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  # test_matplotlib_image_with_multiple_axes may take >60s
  pytestFlags = [
    "--timeout=1024"
  ];

  disabledTestPaths = [
    # Require docker access
    "tests/system_tests"

    # Server connection times out under load
    "tests/unit_tests/test_wandb_login.py"

    # PermissionError: unable to write to .cache/wandb/artifacts
    "tests/unit_tests/test_artifacts/test_wandb_artifacts.py"

    # Requires kfp which is not packaged
    "tests/unit_tests/test_kfp.py"

    # UsageError: This W&B server does not support CES EvalTable logging.
    "tests/unit_tests/test_eval_table_media_ces.py::test_eval_table_writes_supported_media_extensions_to_ces"
    "tests/unit_tests/test_eval_table_media_ces.py::test_image_columns_register_distinct_overlay_class_labels"
    "tests/unit_tests/test_eval_table_media_ces.py::test_image_overlay_class_labels_merge_with_resumed_string_ids"
    "tests/unit_tests/test_eval_table_media_ces.py::test_image_overlay_keys_register_distinct_class_labels"
    "tests/unit_tests/test_eval_table_media_ces.py::test_image_rows_merge_overlay_class_labels"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Breaks in sandbox: "Timed out waiting for wandb service to start"
    "tests/unit_tests/test_job_builder.py"
  ];

  disabledTests = [
    # The conftest mocks out `read_many_from_queue`, which is the agent loop's only throttle.
    # It then spins while the child runs, and the `MagicMock` API retains every heartbeat
    # call (~270MiB/s), OOM-killing the pytest worker.
    "test_agent_config_whitespace_cli_agent"
    "test_agent_subprocess_with_import_readline"

    # Probably failing because of lack of internet access
    # AttributeError: module 'wandb.sdk.launch.registry' has no attribute 'azure_container_registry'. Did you mean: 'elastic_container_registry'?
    "test_registry_from_uri"

    # Require docker
    "test_local_custom_env"
    "test_local_custom_port"
    "test_local_default"

    # Expects python binary to be named `python3` but nix provides `python3.12`
    # AssertionError: assert ['python3.12', 'main.py'] == ['python3', 'main.py']
    "test_get_entrypoint"

    # Require internet access
    "test_audio_refs"
    "test_bind_image"
    "test_check_cors_configuration"
    "test_check_wandb_version"
    "test_from_path_project_type"
    "test_image_accepts_bounding_boxes"
    "test_image_accepts_bounding_boxes_optional_args"
    "test_image_accepts_masks"
    "test_image_accepts_masks_without_class_labels"
    "test_image_seq_to_json"
    "test_max_images"
    "test_media_keys_escaped_as_glob_for_publish"
    "test_parse_path"
    "test_parse_project_path"
    "test_translates_azure_err_to_normal_err"

    # tests assertion if filesystem is compressed
    "test_artifact_file_cache_cleanup"

    # Tries to access a storage disk but there are none in the sandbox
    # psutil.test_disk_out() returns None
    "test_disk_in"
    "test_disk_out"

    # AssertionError: assert is_available('http://localhost:9400/metrics')
    "test_dcgm"

    # MoviePy 2.2.1: TypeError: must be real number, not NoneType
    "test_video_numpy_mp4"

    # MoviePy 2.2.1 rejects samples at t == clip.duration (upstream pins 1.x)
    "test_video_webm_with_shorter_audio"

    # AssertionError: assert not _IS_INTERNAL_PROCESS
    "test_disabled_can_pickle"
    "test_disabled_context_manager"
    "test_mode_disabled"

    # AssertionError: "one of name or plugin needs to be specified"
    "test_opener_works_across_filesystem_boundaries"
    "test_md5_file_hashes_on_mounted_filesystem"

    # AttributeError: 'bytes' object has no attribute 'read'
    "test_rewinds_on_failure"
    "test_smoke"
    "test_handles_multiple_calls"

    # wandb.sdk.launch.errors.LaunchError: Found invalid name for agent MagicMock
    "test_monitor_preempted"
    "test_monitor_failed"
    "test_monitor_running"
    "test_monitor_job_deleted"

    # Timeout >1024.0s
    "test_log_media_prefixed_with_multiple_slashes"
    "test_log_media_saves_to_run_directory"
    "test_log_media_with_path_traversal"
    "test_table_logging_mode_incremental_warns_after_100_increments"

    # HandleAbandonedError / SystemExit when run in sandbox
    "test_makedirs_raises_oserror__uses_temp_dir"
    "test_no_root_dir_access__uses_temp_dir"

    # AssertionError: Not all requests have been executed
    "test_image_refs"

    # AssertionError: logger state differs (pytest's own log capture handlers)
    "test_restore_library_logs_undoes_routing"

    # cursed regression in click 8.4 leads to ansi escapes not being stripped
    # in output. since this output is asserted on in tests, we get failures to
    # match strings.
    # remove when updating to click >= 3.5.0
    # https://github.com/pallets/click/issues/3572
    # https://github.com/wandb/wandb/blob/v0.30.0/requirements/requirements_dev.txt#L3-L4
    "test_finds_synced_runs"
    "test_include_unsynced"
    "test_include_unsynced_mixed"
    "test_reports_rmtree_errors"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # AssertionError: assert not copy2_mock.called
    "test_copy_or_overwrite_changed_no_copy"

    # Fatal Python error: Aborted
    "test_convert_plots"
    "test_gpu_apple"
    "test_image_from_matplotlib_with_image"
    "test_make_plot_media_from_matplotlib_with_image"
    "test_make_plot_media_from_matplotlib_without_image"
    "test_matplotlib_contains_images"
    "test_matplotlib_image"
    "test_matplotlib_plotly_with_multiple_axes"
    "test_matplotlib_to_plotly"
    "test_plotly_from_matplotlib_with_image"

    # RuntimeError: *** -[__NSPlaceholderArray initWithObjects:count:]: attempt to insert nil object from objects[1]
    "test_wandb_image_with_matplotlib_figure"

    # AssertionError: assert 'did you mean https://api.wandb.ai' in '1'
    "test_login_bad_host"

    # Assertion error: 1 != 0 (testing system exit code)
    "test_login_host_trailing_slash_fix_invalid"

    # Breaks in sandbox: "Timed out waiting for wandb service to start"
    "test_setup_offline"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    # AttributeError: '...' object has no attribute '__annotations__'
    "test_watch_graph_torch_jit"
    "test_watch_parameters_torch_jit"
  ];

  passthru = {
    inherit
      wandb-core
      wandb-symon
      parquet-rust-wrapper
      ;
  };

  meta = {
    description = "CLI and library for interacting with the Weights and Biases API";
    homepage = "https://github.com/wandb/wandb";
    changelog = "https://github.com/wandb/wandb/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      GaetanLepage
      samuela
    ];
    mainProgram = "wandb";
    broken = wandb-symon.meta.broken || wandb-core.meta.broken;
  };
})
