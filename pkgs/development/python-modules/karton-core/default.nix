{
  lib,
  aioboto3,
  boto3,
  buildPythonPackage,
  cryptography,
  fastapi,
  fetchFromGitHub,
  httpx2,
  msgspec,
  orjson,
  pydantic,
  pyjwt,
  redis,
  setuptools,
  pytestCheckHook,
  websockets,
}:

buildPythonPackage (finalAttrs: {
  pname = "karton-core";
  version = "6.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "CERT-Polska";
    repo = "karton";
    tag = "v${finalAttrs.version}";
    hash = "sha256-misk1DzsyOCFi4So+eV2JIieaja2K0F4cSbiIFLTSII=";
  };

  build-system = [ setuptools ];

  pythonRelaxDeps = [
    "aioboto3"
    "boto3"
  ];

  dependencies = [
    aioboto3
    boto3
    cryptography
    fastapi
    httpx2
    msgspec
    orjson
    pydantic
    pyjwt
    redis
    websockets
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "karton.core" ];

  disabledTestPaths = [
    # End-to-end tests are disabled
    "tests/e2e/"
  ];

  meta = {
    description = "Distributed malware processing framework";
    homepage = "https://karton-core.readthedocs.io/";
    changelog = "https://github.com/CERT-Polska/karton/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      chivay
      fab
    ];
  };
})
