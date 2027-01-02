{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  requests,
  pytestCheckHook,
  aiohttp,
  pytest-asyncio,
  pytest-cov-stub,
}:

buildPythonPackage (finalAttrs: {
  pname = "py-consul";
  version = "1.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "criteo";
    repo = "py-consul";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZL+DKK/sFXw142KAatwC8Tpor29+L8ruXqJa7SOlvwc=";
  };

  patches = [
    # conftest.py always imports docker and skip all tests that would use it
    ./disable-docker-tests.patch
  ];

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    requests
  ];

  optional-dependencies = {
    asyncio = [
      aiohttp
    ];
  };

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
    pytest-cov-stub
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "consul" ];

  meta = {
    description = "Python client for Consul (https://www.consul.io/)";
    homepage = "https://github.com/criteo/py-consul";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      panicgh
    ];
  };
})
