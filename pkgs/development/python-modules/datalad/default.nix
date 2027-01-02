{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # nativeBuildInputs
  gitMinimal,
  installShellFiles,

  # build-system
  setuptools,
  versioneer,

  # dependencies
  argcomplete,

  # optional-dependencies
  # core:
  platformdirs,
  chardet,
  distro,
  iso8601,
  humanize,
  fasteners,
  packaging,
  patool,
  tqdm,
  annexremote,
  looseversion,
  giturlparse,
  colorama,
  # downloaders:
  boto3,
  keyrings-alt,
  keyring,
  msgpack,
  requests,
  # publish:
  python-gitlab,
  # misc:
  pyperclip,
  python-dateutil,
  # duecredit:
  duecredit,

  # postInstall
  git-annex,

  # tests
  addBinToPathHook,
  bashInteractive,
  curl,
  httpretty,
  p7zip,
  pytest-retry,
  pytest-xdist,
  pytestCheckHook,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "datalad";
  version = "1.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "datalad";
    repo = "datalad";
    tag = finalAttrs.version;
    # Hash variance between Darwin and Linux
    postFetch = ''
      cd "$out"
      rm -rf docs
      rm CLAUDE.md
    '';
    hash = "sha256-ry8Q5RjzG3QlwJ03btu4JWC5Kvm0kCyxTH+8eyN5Lh8=";
  };

  patches = [
    # Do not let one unreadable entry hide all other completion candidates
    ./complete-directories.patch
  ];

  # Remove vendorized versioneer.py
  postPatch = ''
    rm versioneer.py
  '';

  nativeBuildInputs = [
    gitMinimal
    installShellFiles
  ];

  build-system = [
    setuptools
    versioneer
  ];

  dependencies =
    finalAttrs.passthru.optional-dependencies.core
    ++ finalAttrs.passthru.optional-dependencies.downloaders
    ++ finalAttrs.passthru.optional-dependencies.publish
    ++ [
      # Required by the shell completions installed below
      argcomplete
    ];

  optional-dependencies = {
    # order matches upstream pyproject.toml
    core = [
      platformdirs
      chardet
      distro
      iso8601
      humanize
      fasteners
      packaging
      patool
      tqdm
      annexremote
      looseversion
      giturlparse
    ]
    ++ lib.optionals stdenv.hostPlatform.isWindows [ colorama ];
    downloaders = [
      boto3
      keyrings-alt
      keyring
      msgpack
      requests
    ];
    downloaders-extra = [
      # requests-ftp # not in nixpkgs yet
    ];
    publish = [ python-gitlab ];
    misc = [
      argcomplete
      pyperclip
      python-dateutil
    ];
    duecredit = [ duecredit ];
  };

  postInstall = ''
    installShellCompletion --cmd datalad \
      --bash <($out/bin/datalad shell-completion) \
      --zsh  <($out/bin/datalad shell-completion)
    wrapProgram $out/bin/datalad \
      --prefix PATH : "${gitMinimal}/bin:${git-annex}/bin" \
      --prefix PYTHONPATH : "$PYTHONPATH"
  '';

  preCheck = ''
    export DATALAD_TESTS_NONETWORK=1
  ''
  # argcomplete invokes compgen, which is unavailable in non-interactive Bash
  + ''
    export PATH="${bashInteractive}/bin:$PATH"
  '';

  disabledTestMarks = [
    "flaky"
  ];

  disabledTests = [
    # Tries to run `git` and fails
    "test_reckless"
    "test_create"
    "test_subsuperdataset_save"

    # Tries to spawn a subshell and fails
    "test_shell_completion_source"

    # Times out
    "test_rerun_unrelated_nonrun_left_run_right"

    # Top eight slowest in descending order
    "test_files_split"
    "test_gitannex_local"
    "test_save_hierarchy"
    "test_recurse_existing"
    "test_source_candidate_subdataset"
    "test_get_subdatasets"
    "test_gitrepo_save_all"
    "test_ria_postclonecfg"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # pbcopy not found
    "test_wtf"
    # hangs
    "test_keyring"
  ];

  nativeCheckInputs = [
    addBinToPathHook
    bashInteractive
    curl
    git-annex
    httpretty
    p7zip
    pytest-retry
    pytest-xdist
    pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  pytestFlags = [
    # Deprecated in 3.13. Use exc_type_str instead.
    "-Wignore::DeprecationWarning"
  ];

  # Tests use ports on localhost
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "datalad" ];

  meta = {
    description = "Keep code, data, containers under control with git and git-annex";
    homepage = "https://www.datalad.org";
    changelog = "https://github.com/datalad/datalad/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "datalad";
    maintainers = with lib.maintainers; [
      renesat
      malik
      sarahec
    ];
  };
})
