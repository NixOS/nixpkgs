{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatch-vcs,
  hatchling,

  # dependencies
  beartype,
  rich,
  typing-extensions,

  # tests
  ipython,
  numpy,
  pytestCheckHook,
  pytest-benchmark,
  sybil,
}:

buildPythonPackage (finalAttrs: {
  pname = "plum-dispatch";
  version = "2.11.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "beartype";
    repo = "plum";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XN8GRObzm1NddpfiRSMfK05FJxN4tkIf/Iz5/S4jw/w=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    beartype
    rich
    typing-extensions
  ];

  pythonImportsCheck = [ "plum" ];

  nativeCheckInputs = [
    ipython
    numpy
    pytestCheckHook
    pytest-benchmark
    sybil
  ];

  meta = {
    description = "Multiple dispatch in Python";
    homepage = "https://github.com/beartype/plum";
    changelog = "https://github.com/beartype/plum/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
