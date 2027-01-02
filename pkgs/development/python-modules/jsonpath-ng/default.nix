{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hypothesis,
  pyfakefs,
  pytestCheckHook,
  pyyaml,
}:

buildPythonPackage (finalAttrs: {
  pname = "jsonpath-ng";
  version = "1.18.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jsonpath-ng";
    repo = "jsonpath-ng";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Oufb+rNfDQSmVwQ5FjqFFVQEAyLrnM4Uw/dhQmPGd6w=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [
    hypothesis
    pyfakefs
    pytestCheckHook
    pyyaml
  ];

  disabledTestPaths = [
    "tests/benchmarks"
  ];

  pythonImportsCheck = [ "jsonpath_ng" ];

  meta = {
    description = "JSONPath implementation";
    homepage = "https://github.com/jsonpath-ng/jsonpath-ng";
    changelog = "https://github.com/jsonpath-ng/jsonpath-ng/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "jsonpath_ng";
  };
})
