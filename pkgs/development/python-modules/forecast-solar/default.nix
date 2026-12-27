{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  aiohttp,
  aresponses,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-freezer,
  pytest9_1CheckHook,
  syrupy,
  uv-build,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "forecast-solar";
  version = "6.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "home-assistant-libs";
    repo = "forecast_solar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vRISC/LoP3Lv9/DcB+Unfsy6nxSoBrFjR1ZI4AqcKzc=";
  };

  build-system = [ uv-build ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  dependencies = [
    aiohttp
    yarl
  ];

  pythonImportsCheck = [ "forecast_solar" ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    pytest-cov-stub
    pytest-freezer
    pytest9_1CheckHook
    syrupy
  ];

  disabledTests = [
    # "Error while resolving Forecast.Solar API address"
    "test_api_key_validation"
    "test_estimated_forecast"
    "test_internal_session"
    "test_json_request"
    "test_plane_validation"
    "test_status_400"
    "test_status_401"
    "test_status_422"
    "test_status_429"
  ];

  meta = {
    changelog = "https://github.com/home-assistant-libs/forecast_solar/releases/tag/${finalAttrs.src.tag}";
    description = "Asynchronous Python client for getting forecast solar information";
    homepage = "https://github.com/home-assistant-libs/forecast_solar";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
