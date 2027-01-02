{
  lib,
  aiohttp,
  aioresponses,
  buildPythonPackage,
  fetchFromGitHub,
  orjson,
  pytest-aiohttp,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
  tomlkit,
}:

buildPythonPackage (finalAttrs: {
  pname = "pydeconz";
  version = "121";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Kane610";
    repo = "deconz";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cqqYEWd1sDL/6Xs4IeIcXwFXy2b6M9sUJFIqWtvsdHU=";
  };

  pythonRelaxBuildSystem = [ "setuptools" ];

  pythonRemoveBuildSystem = [ "wheel" ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    orjson
  ];

  nativeCheckInputs = [
    aioresponses
    pytest-aiohttp
    pytest-cov-stub
    pytestCheckHook
    tomlkit
  ];

  pythonImportsCheck = [ "pydeconz" ];

  meta = {
    description = "Python library wrapping the Deconz REST API";
    homepage = "https://github.com/Kane610/deconz";
    changelog = "https://github.com/Kane610/deconz/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "pydeconz";
  };
})
