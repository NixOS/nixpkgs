{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchFromGitHub,
  pycognito,
  pytest-asyncio,
  pytest-timeout,
  pytestCheckHook,
  setuptools-scm,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyschlage";
  version = "2026.11.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dknowles2";
    repo = "pyschlage";
    tag = finalAttrs.version;
    hash = "sha256-rJjd4ea6RbGElFgCfTXF7SOPJzpHxPp2hYHds9Ec/h0=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    aiohttp
    pycognito
  ];

  nativeCheckInputs = [
    pytest-asyncio
    pytest-timeout
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pyschlage" ];

  disabledTests = [
    # AssertionError
    "test_check_token_dst_fallback"
  ];

  meta = {
    description = "Library for interacting with Schlage Encode WiFi locks";
    homepage = "https://github.com/dknowles2/pyschlage";
    changelog = "https://github.com/dknowles2/pyschlage/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
