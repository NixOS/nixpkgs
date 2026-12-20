{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  lxml,
  typer,

  # optional-dependencies
  saxonche,

  # tests
  pytestCheckHook,
  python-docx,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "doclang";
  version = "0.11.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "doclang-project";
    repo = "doclang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7kmQA8oEXxXqvhKjfTkOO8ADv3DAnNBwMwCJc6rNv7s=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    lxml
    typer
  ];

  optional-dependencies = {
    schematron-saxon = [
      saxonche
    ];
  };

  pythonImportsCheck = [ "doclang" ];

  nativeCheckInputs = [
    pytestCheckHook
    python-docx
    versionCheckHook
  ];

  # Schematron validation needs saxonche, which is unfree and thus not used for tests
  disabledTests = [
    "test_cli_migrate_archive"
    "test_cli_migrate_from"
    "test_cli_migrate_json"
    "test_cli_migrate_prints_document_and_reports_changes"
    "test_cli_migrate_rejects_invalid_input"
    "test_cli_migrate_strict_fails_and_lists_changes"
    "test_cli_migrate_writes_output_file"
    "test_cli_validate_reports_archive_errors"
    "test_documentation_xml_snippets_are_valid"
    "test_validate_valid_document"
  ];

  disabledTestPaths = [
    "tests/test_migration.py"
    "tests/test_packaging.py"
    "tests/test_validation.py"
  ];

  meta = {
    description = "DocLang spec and reference toolkit";
    homepage = "https://github.com/doclang-project/doclang";
    changelog = "https://github.com/doclang-project/doclang/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "doclang";
  };
})
