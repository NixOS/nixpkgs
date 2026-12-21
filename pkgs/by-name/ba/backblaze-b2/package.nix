{
  lib,
  python3Packages,
  fetchFromGitHub,
  installShellFiles,
  testers,
  backblaze-b2,
  # executable is renamed to backblaze-b2 by default, to avoid collision with boost's 'b2'
  execName ? "backblaze-b2",
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "b2";
  version = "5.0.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Backblaze";
    repo = "B2_Command_Line_Tool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FRC4qiDLs3eoIu6pAEGJU1AQJ8en0XJghWRKYO1f2VQ=";
  };

  patches = [ ./fix-pythonpath-tests.patch ];

  nativeBuildInputs = with python3Packages; [
    installShellFiles
    argcomplete
  ];

  build-system = with python3Packages; [
    hatchling
    hatch-vcs
  ];

  dependencies = with python3Packages; [
    argcomplete
    arrow
    b2sdk
    docutils
    platformdirs
    rst2ansi
    setuptools
    tabulate
    tqdm
  ];

  pythonRelaxDeps = [
    "docutils"
    "tabulate"
  ];

  nativeCheckInputs = with python3Packages; [
    backoff
    more-itertools
    pexpect
    pytestCheckHook
    pytest-xdist
    pyyaml
    tenacity
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = [
    # Test requires network
    "test/integration/test_b2_command_line.py"
    "test/integration/test_tqdm_closer.py"
    # it's hard to make it work on nix
    "test/integration/test_autocomplete.py"
    "test/unit/test_console_tool.py"
    # this one causes successive tests to fail
    "test/unit/_cli/test_autocomplete_cache.py"
    # Requires git history and release tooling
    "test/release/test_changelog.py"
  ];

  disabledTests = [
    # Autocomplete is not successful in a sandbox
    "test_autocomplete_installer"
    "test_help"
    "test_install_autocomplete"
    # The sandbox filesystem does not support user extended attributes
    "test_add_or_update_shell_section_preserves_extended_attributes"
    # Require a git checkout
    "test_contract_points_to_tracked_executable"
    "test_contract_rows_point_to_one_tracked_executable"
    "test_contract_is_simulator_only_and_points_to_the_executable"
  ];

  postInstall =
    lib.optionalString (execName != "b2") ''
      mv "$out/bin/b2" "$out/bin/${execName}"
    ''
    + ''
      installShellCompletion --cmd ${execName} \
        --bash <(register-python-argcomplete ${execName}) \
        --zsh <(register-python-argcomplete ${execName})
    '';

  passthru.tests.version =
    (testers.testVersion {
      package = backblaze-b2;
      command = "${execName} version --short";
    }).overrideAttrs
      (old: {
        # workaround the error: Permission denied: '/homeless-shelter'
        # backblaze-b2 fails to create a 'b2' directory under the XDG config path
        preHook = ''
          export HOME=$(mktemp -d)
        '';
      });

  meta = {
    description = "Command-line tool for accessing the Backblaze B2 storage service";
    homepage = "https://github.com/Backblaze/B2_Command_Line_Tool";
    maintainers = with lib.maintainers; [ phaer ];
    changelog = "https://github.com/Backblaze/B2_Command_Line_Tool/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "backblaze-b2";
  };
})
