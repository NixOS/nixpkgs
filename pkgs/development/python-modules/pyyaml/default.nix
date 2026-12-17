{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cython,
  setuptools,
  libyaml,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyyaml";
  version = "6.0.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "yaml";
    repo = "pyyaml";
    tag = finalAttrs.version;
    hash = "sha256-HOc6K4EXLW+v8pStka4y8s5XcLX1YdzRzgYbfg4Z92M=";
  };

  build-system = [
    cython
    setuptools
  ];

  buildInputs = [ libyaml ];

  pythonImportsCheck = [ "yaml" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    changelog = "https://github.com/yaml/pyyaml/blob/${finalAttrs.src.tag}/CHANGES";
    description = "Next generation YAML parser and emitter for Python";
    homepage = "https://github.com/yaml/pyyaml";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
