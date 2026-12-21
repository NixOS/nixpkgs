{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  pytorch-lightning,
  torch,
  venngram,

  # tests
  pytestCheckHook,
  pythonAtLeast,
}:

buildPythonPackage (finalAttrs: {
  pname = "finetuning-scheduler";
  version = "2.15.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "speediedan";
    repo = "finetuning-scheduler";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6WIX9tj+AJ2ksznpo7hLHqwei0i/YnSsgu2P/koLwwg=";
  };

  build-system = [ setuptools ];

  pythonRelaxDeps = [
    "pytorch-lightning"
  ];

  dependencies = [
    pytorch-lightning
    torch
    venngram
  ];

  # needed while lightning is installed as package `pytorch-lightning` rather than`lightning`:
  env.PACKAGE_NAME = "pytorch";

  postPatch =
    # The standalone conversion only rewrites imports, not hardcoded `lightning.pytorch` logger names
    ''
      substituteInPlace \
        src/finetuning_scheduler/lightning/fts.py \
        src/finetuning_scheduler/strategy_adapters/fsdp.py \
        tests/conftest.py \
        tests/test_core_characterization.py \
        tests/test_core_dist_exceptions.py \
        tests/test_phase_characterization.py \
        --replace-fail '"lightning.pytorch' '"pytorch_lightning'
    '';

  preCheck =
    # /usr/bin/env is not available in the sandbox
    ''
      patchShebangs scripts
      substituteInPlace tests/test_gpu_lease_retry.py \
        --replace-fail \
          "#!/usr/bin/env bash" \
          "#!${stdenv.shell}"
    '';

  nativeCheckInputs = [
    pytestCheckHook
  ];

  enabledTestPaths = [ "tests" ];
  disabledTestPaths = [
    # ModuleNotFoundError: No module named 'gpu_epsilon' (upstream GPU CI tooling)
    "tests/test_phase_evidence_config.py"
    "tests/test_release_eligibility.py"
    "tests/test_special_tests_config.py"
  ];
  disabledTests = [
    # AssertionError: assert 'lightning @ git+' in 'lightning>=2.5.0,<2.5.6'
    "test_get_lightning_requirement"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    # RuntimeError: torch.compile is not supported on Python 3.14+
    "test_fts_dynamo_enforce_p0"
    "test_fts_dynamo_resume"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isAarch64 && stdenv.hostPlatform.isLinux) [
    # slightly exceeds numerical tolerance on aarch64-linux:
    "test_fts_frozen_bn_track_running_stats"

    # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
    # RuntimeError: Failed to initialize cpuinfo!
    "test_fsdp_fp16_computes_in_half_precision"
  ];

  pythonImportsCheck = [ "finetuning_scheduler" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "PyTorch Lightning extension for foundation model experimentation with flexible fine-tuning schedules";
    homepage = "https://finetuning-scheduler.readthedocs.io";
    changelog = "https://github.com/speediedan/finetuning-scheduler/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ bcdarwin ];
  };
})
