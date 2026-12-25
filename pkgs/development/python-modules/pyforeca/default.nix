{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyforeca";
  version = "0.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "foreca-dev";
    repo = "pyforeca";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sGCyzQOr+1dFoyEDSLdmRnRZJj42UsTqfOKBq9ro2bo=";
  };

  build-system = [ hatchling ];

  dependencies = [ aiohttp ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pyforeca" ];

  meta = {
    description = "Async Python client for the Foreca Weather API";
    homepage = "https://github.com/foreca-dev/pyforeca";
    changelog = "https://github.com/foreca-dev/pyforeca/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
