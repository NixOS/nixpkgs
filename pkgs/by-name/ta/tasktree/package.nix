{
  lib,
  python3Packages,
  fetchPypi,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "tasktree";
  version = "1.6.0";
  pyproject = true;

  # The sources on GitHub have a placeholder in place of the version
  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-s0Uj+RJrg5jD5sPwAPUPoFvBG2g8DwXhWRXhsGe5XYQ=";
  };

  build-system = with python3Packages; [ hatchling ];

  dependencies = with python3Packages; [
    click
    colorama
    jinja2
    jsonschema
    lsprotocol
    pathspec
    platformdirs
    pygls
    pyyaml
    rich
    tree-sitter
    tree-sitter-yaml
    typer
  ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  # The end-to-end tests need Docker, Nix or uv
  enabledTestPaths = [
    "tests/unit"
    "tests/integration"
  ];

  disabledTests = [
    # These check a source checkout, not an installed package
    "test_a_source_or_editable_install_resolves_the_authored_copy"
    "test_source_checkout_resolves_to_the_authored_copy"
  ];

  # Some tests run recipes that call tt
  preCheck = ''
    export PATH="$out/bin:$PATH"
  '';

  pythonImportsCheck = [
    "tasktree"
    "tasktree.lsp.server"
  ];

  meta = {
    description = "Task automation tool with incremental execution";
    homepage = "https://github.com/kevinchannon/tasktree";
    changelog = "https://github.com/kevinchannon/tasktree/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kevinchannon ];
    mainProgram = "tt";
  };
})
