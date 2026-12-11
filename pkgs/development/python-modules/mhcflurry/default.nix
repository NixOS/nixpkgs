{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  argcomplete,
  datacache,
  matplotlib,
  mhcgnomes,
  numpy,
  pandas,
  platformdirs,
  pyyaml,
  scikit-learn,
  threadpoolctl,
  torch,
  tqdm,

  # tests
  addBinToPathHook,
  ahocorasick-rs,
  gitMinimal,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "mhcflurry";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.5.38";
=======
<<<<<<< HEAD
  version = "2.5.38";
=======
  version = "2.5.43";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.5.43";
=======
  version = "2.5.38";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "openvax";
    repo = "mhcflurry";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-52o49Y0jI5mgUzRG73c3LLQ0CBuaJ0GLSapK5ykZleM=";
=======
<<<<<<< HEAD
    hash = "sha256-52o49Y0jI5mgUzRG73c3LLQ0CBuaJ0GLSapK5ykZleM=";
=======
    hash = "sha256-Ufx5VeLv5eE+NKLnMInFUMeY+rJP4l4crarz6iH1OiQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Ufx5VeLv5eE+NKLnMInFUMeY+rJP4l4crarz6iH1OiQ=";
=======
    hash = "sha256-52o49Y0jI5mgUzRG73c3LLQ0CBuaJ0GLSapK5ykZleM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    argcomplete
    datacache
    matplotlib
    mhcgnomes
    numpy
    pandas
    platformdirs
    pyyaml
    scikit-learn
    threadpoolctl
    torch
    tqdm
  ];

  nativeCheckInputs = [
    addBinToPathHook # Some tests invoke the `mhcflurry` executable
    ahocorasick-rs
    gitMinimal
    pytestCheckHook
    versionCheckHook
  ];

  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    # The default `macosx` matplotlib backend aborts (SIGABRT) in the darwin sandbox
    MPLBACKEND = "Agg";
  };

  # Test subprocesses override PYTHONPATH, hiding dependencies: extend it instead
  postPatch = ''
    substituteInPlace test/test_cli_completion.py \
      --replace-fail \
        'env["PYTHONPATH"] = str(REPO_DIR)' \
        'env["PYTHONPATH"] = str(REPO_DIR) + os.pathsep + os.environ["PYTHONPATH"]'
    substituteInPlace test/test_cli_startup.py \
      --replace-fail \
        "env['PYTHONPATH'] = root" \
        "env['PYTHONPATH'] = root + os.pathsep + os.environ['PYTHONPATH']" \
      --replace-fail \
        "env['PYTHONPATH'] = str(Path(__file__).resolve().parents[1])" \
        "env['PYTHONPATH'] = str(Path(__file__).resolve().parents[1]) + os.pathsep + os.environ['PYTHONPATH']" \
      --replace-fail \
        "env = dict(os.environ, PYTHONPATH=root)" \
        "env = dict(os.environ, PYTHONPATH=root + os.pathsep + os.environ['PYTHONPATH'])"
  '';

  disabledTests = [
    # RuntimeError: Missing MHCflurry downloadable file: /homeless-shelter/.local...
    "test_a1_mage_epitope_downloaded_models"
    "test_a1_titin_epitope_downloaded_models"
    "test_a2_hiv_epitope_downloaded_models"
    "test_allele_specific_affinity_predictions"
    "test_basic"
    "test_caching"
    "test_canonicalize_allele_series_against_real_allele_sequences"
    "test_canonicalize_allele_series_resolves_a_real_retired_alias"
    "test_class1_neural_network_a0205_training_accuracy"
    "test_commandline_sequences"
    "test_correlation"
    "test_csv"
    "test_downloaded_predictor"
    "test_downloaded_predictor_gives_percentile_ranks"
    "test_downloaded_predictor_invalid_peptides"
    "test_downloaded_predictor_is_savable"
    "test_downloaded_predictor_is_serializable"
    "test_downloaded_predictor_small"
    "test_fasta"
    "test_fasta_50nm"
    "test_merge"
    "test_no_csv"
    "test_on_hpv"
    "test_pan_allele_affinity_predictions"
    "test_predictor_canonicalize_matches_resolver"
    "test_presentation_predictions"
    "test_run_cluster_parallelism"
    "test_run_parallel"
    "test_run_serial"
    "test_selected_peptides_mhcflurry_matches_csv"
    "test_selected_peptides_netmhcpan_affinity_close"
    "test_speed_allele_specific"
    "test_speed_pan_allele"
    "test_stdout_contains_only_parseable_csv"
    "test_training_is_reproducible_from_seed"
    "test_training_retains_noncanonical_allele_names"

    # FileNotFoundError: [Errno 2] No such file or directory: '/build/pytest-.../fake_mhctools.py'
    # (`#!/usr/bin/env python3` shebang)
    "test_eval_paper_figures_external_predictors_adds_columns"

    # Flaky: relies on `os.utime(path, None)` producing a strictly newer mtime than a file
    # written just before, which fails with coarse filesystem timestamps (seen on aarch64-linux)
    "test_interrupted_dual_format_calibration_loads_the_newer_file"

    # Release tooling: requires the source tree to be a git checkout
    "test_brev_postprocess_archive_includes_release_holdout"
    "test_deploy_creates_draft_noninteractively_with_release_notes"
    "test_deploy_packages_only_requested_processing_variants"
    "test_deploy_rejects_artifacts_from_a_different_commit"
    "test_deploy_trained_models_presentation_only_packages_single_tarball"
    "test_release_workflow_brev_prepare_uses_remote_postprocess"
    "test_release_workflow_ssh_preflight_is_dry_run_visible"
    "test_release_workflow_validates_selected_runplz_interpreter"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # assert 2 == 1 (torch thread count in forked worker)
    "test_forked_worker_applies_runtime_cpu_thread_budget"
  ];

  disabledTestPaths = [
    # RuntimeError: Missing MHCflurry downloadable file: /homeless-shelter/.local...
    "test/test_changing_allele_representations.py"
    "test/test_class1_affinity_predictor.py"
    "test/test_class1_pan.py"
    "test/test_doctest.py"
    "test/test_predict_scan_command.py"
    "test/test_torch_baseline_regression.py"

    # Release tooling: requires the source tree to be a git checkout
    "test/test_deploy_percent_ranks.py"
    "test/test_release_provenance.py"
  ];

  pythonImportsCheck = [ "mhcflurry" ];

  meta = {
    description = "Peptide-MHC I binding affinity prediction";
    homepage = "https://github.com/openvax/mhcflurry";
    mainProgram = "mhcflurry";
    changelog = "https://github.com/openvax/mhcflurry/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ samuela ];
  };
})
