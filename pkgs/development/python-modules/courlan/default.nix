{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  urllib3,

  # tests
  pytest-httpserver,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "courlan";
  version = "1.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "adbar";
    repo = "courlan";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9noxPEbIV+ZlPwqriAzV0DxpxsYfTQ8prRvxBxsoHgg=";
  };

  build-system = [ setuptools ];

  pythonRelaxDeps = [
    "urllib3"
  ];
  dependencies = [
    urllib3
  ];

  nativeCheckInputs = [
    pytest-httpserver
    pytestCheckHook
  ];

  pythonImportsCheck = [ "courlan" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Clean, filter and sample URLs to optimize data collection";
    homepage = "https://github.com/adbar/courlan";
    changelog = "https://github.com/adbar/courlan/blob/${finalAttrs.src.tag}/HISTORY.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jokatzke ];
    mainProgram = "courlan";
  };
})
