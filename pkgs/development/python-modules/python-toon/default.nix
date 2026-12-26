{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-toon";
  version = "0.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "xaviviro";
    repo = "python-toon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TogiwfV6J3VBqH2g+CNpYkudSAuvMYgZFmXszc78yPk=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "toon" ];

  meta = {
    description = "TOON (Token-Oriented Object Notation) encoder/decoder for Python";
    homepage = "https://github.com/xaviviro/python-toon";
    changelog = "https://github.com/xaviviro/python-toon/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
