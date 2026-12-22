{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  rich,
  typing-extensions,
  type-lens,
  attrs,
  docutils,
  docstring-parser,
  pytestCheckHook,
  pytest-markdown-docs,
  sphinx,
}:

buildPythonPackage (finalAttrs: {
  pname = "cappa";
  version = "0.33.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "DanCardin";
    repo = "cappa";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pFveZVfrGGGw/pjxn9q5O08RCYnOGNAdykYXz5Y8GHQ=";
  };

  build-system = [ hatchling ];

  dependencies = [
    rich
    typing-extensions
    type-lens
  ];

  optional-dependencies = {
    docstring = [ docstring-parser ];
  };

  nativeCheckInputs = [
    attrs
    docutils
    pytestCheckHook
    pytest-markdown-docs
    # invocked by a used
    sphinx
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  enabledTestPaths = [ "tests" ];

  disabledTests = [
    # extra trailing space
    "test_line_wraps_correctly_with_terminal_escape_codes"
  ];

  pythonImportsCheck = [ "cappa" ];

  meta = {
    description = "Declarative CLI argument parser";
    homepage = "https://github.com/DanCardin/cappa";
    changelog = "https://github.com/DanCardin/cappa/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sigmanificient ];
  };
})
