{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  numpy,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "mockito";
  version = "2.0.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kaste";
    repo = "mockito-python";
    tag = finalAttrs.version;
    hash = "sha256-jDuqum1nLvA1CnFXyv+j4Znvni/jwyTLDzBNqUSnhvU=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeCheckInputs = [
    numpy
    pytestCheckHook
  ];

  pythonImportsCheck = [ "mockito" ];

  meta = {
    description = "Spying framework";
    homepage = "https://github.com/kaste/mockito-python";
    changelog = "https://github.com/kaste/mockito-python/blob/${finalAttrs.src.tag}/CHANGES.txt";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
