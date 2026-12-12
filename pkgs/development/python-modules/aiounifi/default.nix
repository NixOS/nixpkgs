{
  lib,
  aiohttp,
  aioresponses,
  buildPythonPackage,
  fetchFromGitHub,
  orjson,
  pyotp,
  pytest-aiohttp,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  pythonOlder,
  segno,
  setuptools,
  trustme,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiounifi";
  version = "103";
  pyproject = true;

  disabled = pythonOlder "3.13";

  src = fetchFromGitHub {
    owner = "Kane610";
    repo = "aiounifi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AgV0/V5sEqg2QDic857UluWyeB1h+mnQNXBhItPxsS0=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools==84.2.1" "setuptools" \
      --replace-fail "wheel==0.48.0" "wheel"

    # Bind the test server to a free port so concurrent builds do not collide
    substituteInPlace tests/test_controller.py \
      --replace-fail "await aiohttp_server(app, port=8443, ssl=ssl_context)" "server = await aiohttp_server(app, ssl=ssl_context)" \
      --replace-fail 'ClientSession(), "0.0.0.0", username="user", password="pass", ssl_context=False' \
        'ClientSession(), "0.0.0.0", username="user", password="pass", port=server.port, ssl_context=False'
  '';

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    orjson
    pyotp
    segno
  ];

  nativeCheckInputs = [
    aioresponses
    pytest-aiohttp
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    trustme
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "aiounifi" ];

  meta = {
    description = "Python library for communicating with Unifi Controller API";
    homepage = "https://github.com/Kane610/aiounifi";
    changelog = "https://github.com/Kane610/aiounifi/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "aiounifi";
  };
})
