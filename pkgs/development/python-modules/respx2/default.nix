{
  buildPythonPackage,
  fetchFromGitHub,
  flask,
  httpcore2,
  httpx2,
  lib,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
  starlette,
  trio,
}:

buildPythonPackage (finalAttrs: {
  pname = "respx2";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ods";
    repo = "respx2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0yMwpBl55ZmYs5UZpztsaZ9dBhlbbltTa5vHpDGy8HQ=";
  };

  build-system = [ setuptools ];

  dependencies = [
    httpcore2
    httpx2
  ];

  pythonImportsCheck = [ "respx2" ];

  nativeCheckInputs = [
    flask
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    starlette
    trio
  ];

  meta = {
    changelog = "https://github.com/ods/respx2/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Utility for mocking out the Python HTTPX2 and HTTP Core libraries";
    homepage = "https://github.com/ods/respx2";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
