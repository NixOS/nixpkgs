{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  argon2-cffi,
  cryptography,
  aioresponses,
  pytest-asyncio,
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "fmd-api";
  version = "3.2.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "devinslick";
    repo = "fmd_api";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4/LfaF/j03wS5ihFgngg6veToI9q4xSskN15vDFmT1Q=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    argon2-cffi
    cryptography
  ];

  nativeCheckInputs = [
    aioresponses
    pytest-asyncio
    pytestCheckHook
  ];

  # These need a full FMD server to run against
  disabledTestPaths = [ "tests/functional" ];

  pythonImportsCheck = [ "fmd_api" ];

  meta = {
    description = "Python client for the FMD (Find My Device) server API";
    homepage = "https://github.com/devinslick/fmd_api";
    changelog = "https://github.com/devinslick/fmd_api/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kilyanni ];
  };
})
