{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  uv-build,

  # dependencies
  pytest,
  ty,

  # tests
  pytestCheckHook,
  pytest-cov,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytest-ty";
  version = "0.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "boidolr";
    repo = "pytest-ty";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DF9hyUGjY7YhNrDMLSIcPPyPOPeeQ+R39adk652PZ5A=";
  };

  build-system = [ uv-build ];

  dependencies = [
    pytest
    ty
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov
  ];

  pythonImportsCheck = [ "pytest_ty" ];

  meta = {
    description = "Pytest plugin to run the ty type checker";
    homepage = "https://github.com/boidolr/pytest-ty";
    changelog = "https://github.com/boidolr/pytest-ty/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ berquist ];
  };
})
