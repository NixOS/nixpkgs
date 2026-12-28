{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytest9_1CheckHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-timeout,
}:

buildPythonPackage (finalAttrs: {
  pname = "async-lru";
  version = "2.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "aio-libs";
    repo = "async-lru";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BN1jINNHis3oI8Bp/JF+dMcpJNHePiQx2O1vtM+TJIQ=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [
    pytest9_1CheckHook
    pytest-asyncio
    pytest-cov-stub
    pytest-timeout
  ];

  pythonImportsCheck = [ "async_lru" ];

  meta = {
    changelog = "https://github.com/aio-libs/async-lru/releases/tag/${finalAttrs.src.tag}";
    description = "Simple lru cache for asyncio";
    homepage = "https://github.com/wikibusiness/async_lru";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
