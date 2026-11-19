{
  lib,
  buildPythonPackage,
  click,
  fetchFromGitHub,
  grimp,
  hatchling,
  nix-update-script,
  pytestCheckHook,
  pyyaml,
  rich,
}:

buildPythonPackage rec {
  pname = "import-linter";
  version = "2.17";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "import-linter";
    repo = "import-linter";
    tag = "v${version}";
    hash = "sha256-F1vBAsWqc+p3vwleARIQGc6W/C5rvCGbF5dbWxinXFM=";
  };

  build-system = [ hatchling ];

  dependencies = [
    click
    grimp
    rich
  ];

  nativeCheckInputs = [
    pyyaml
    pytestCheckHook
  ];

  enabledTestPaths = [ "tests" ];

  disabledTestPaths = [
    # Benchmarks need pytest-benchmark and only measure performance.
    "tests/benchmarking"
    # The UI tests need the optional [ui] dependencies (fastapi, uvicorn and
    # httpx for fastapi.testclient). They also spawn the `import-linter`
    # console script, which does not exist yet while checkPhase runs.
    "tests/functional/test_ui.py"
    "tests/unit/ui"
  ];

  pythonImportsCheck = [ "importlinter" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lint your Python architecture";
    homepage = "https://github.com/import-linter/import-linter";
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.fluffy-den ];
    mainProgram = "lint-imports";
  };
}
