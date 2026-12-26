{
  lib,
  python3Packages,
  fetchFromGitHub,
  runtimeShell,
  installShellFiles,
  dash,
  testers,
  pdm,
}:

python3Packages.buildPythonApplication rec {
  pname = "pdm";
  version = "2.30.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pdm-project";
    repo = "pdm";
    tag = version;
    hash = "sha256-MsR6nLWGmqCmCSBjBvj1I4pYUIZVjMfynAVzk6Jb0AE=";
  };

  postPatch = ''
    ${python3Packages.python.pythonOnBuildForHost.interpreter} tasks/complete.py
  '';

  nativeBuildInputs = [ installShellFiles ];

  build-system = with python3Packages; [
    pdm-backend
    pdm-build-locked
  ];

  dependencies =
    with python3Packages;
    [
      argcomplete
      blinker
      certifi
      dep-logic
      filelock
      findpython
      hishel
      httpx2
      installer
      packaging
      pbs-installer
      platformdirs
      pyproject-hooks
      python-dotenv
      resolvelib
      rich
      shellingham
      tomlkit
      truststore
      unearth
      id
      virtualenv
    ]
    ++ hishel.optional-dependencies.httpx2
    ++ httpx2.optional-dependencies.socks
    ++ pbs-installer.optional-dependencies.download;

  makeWrapperArgs = [
    "--set"
    "PDM_CHECK_UPDATE"
    "0"
  ];

  # Silence network warning during pypaInstallPhase
  # by disabling latest version check
  preInstall = ''
    export PDM_CHECK_UPDATE=0
  '';

  postInstall = ''
    export PDM_LOG_DIR=/tmp/pdm/log
    $out/bin/pdm completion bash >pdm.bash
    $out/bin/pdm completion fish >pdm.fish
    $out/bin/pdm completion zsh >pdm.zsh
    installShellCompletion pdm.{bash,fish,zsh}
    unset PDM_LOG_DIR
  '';

  nativeCheckInputs = [
    dash
  ]
  ++ (with python3Packages; [
    first
    pytestCheckHook
    pytest-mock
    pytest-xdist
    pytest-httpserver
  ]);

  disabledTestMarks = [ "network" ];

  preCheck = ''
    export HOME=$TMPDIR
    unset SSL_CERT_FILE
    substituteInPlace tests/cli/test_run.py \
      --replace-fail "/bin/bash" "${runtimeShell}"
  '';

  disabledTests = [
    "test_completion_bash_runs_without_bash_completion_pkg"
    "test_completion_engine_uses_file_directives"

    # pythonfinder isn't aware of nix's python infrastructure
    "test_use_wrapper_python"
    "test_build_with_no_isolation"
    "test_run_script_with_inline_metadata"

    # touches the network
    "test_find_candidates_from_find_links"
    "test_lock_all_with_excluded_groups"
    "test_find_interpreters_with_PDM_IGNORE_ACTIVE_VENV"
    "test_build_distributions"
    "test_init_project_respect"
    "test_use_python_write_file_multiple_versions"
    "test_repository_get_token_from_oidc"
    "test_repository_get_token_misconfigured_github"
  ];

  __darwinAllowLocalNetworking = true;

  passthru.tests.version = testers.testVersion { package = pdm; };

  meta = {
    homepage = "https://pdm-project.org";
    changelog = "https://github.com/pdm-project/pdm/releases/tag/${version}";
    description = "Modern Python package and dependency manager supporting the latest PEP standards";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      cpcloud
      natsukium
      misilelab
    ];
    mainProgram = "pdm";
  };
}
