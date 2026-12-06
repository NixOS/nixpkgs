{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,
  # Build system
  setuptools,
  # Dependencies
  httpx,
  pycryptodome,
  requests,
  requests-toolbelt,
  websockets,
  # Optional dependencies
  aiohttp,
  fastapi,
  uvicorn,
  flask,
  # Tests
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "lark-oapi";
  version = "1.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "larksuite";
    repo = "oapi-sdk-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-A2cjYwa1HAMTXHfi6jPaASD++Ca8ozsDvYFv19gXIgw=";
  };

  build-system = [ setuptools ];

  dependencies = [
    httpx
    pycryptodome
    requests
    requests-toolbelt
    websockets
  ];

  optional-dependencies = {
    aiohttp = [
      aiohttp
    ];
    fastapi = [
      fastapi
      uvicorn
    ];
    flask = [
      flask
    ];
  };

  # websockets 16.0 is compatible despite the <16 metadata constraint
  pythonRelaxDeps = [ "websockets" ];

  # Tests
  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  # stop() doesn't cancel the in-flight bot identity fetch,
  # so start() can block for up to 10s while the test only waits 2s.
  # https://github.com/larksuite/oapi-sdk-python/issues/159
  disabledTests = [
    "test_stop_during_pre_ws_start_prevents_late_ws_creation"
  ];

  pythonImportsCheck = [ "lark_oapi" ];

  enabledTestPaths = [
    "lark_oapi/channel/tests"
  ];

  disabledTestPaths = [
    "lark_oapi/channel/tests/test_client_lifecycle.py" # Inconsistent test
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Larksuite development interface SDK";
    homepage = "https://github.com/larksuite/oapi-sdk-python";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      knightfemale
      LodWKobku
    ];
  };
})
