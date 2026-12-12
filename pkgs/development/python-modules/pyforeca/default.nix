{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pythonOlder,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyforeca";
  version = "0.4.1";
  pyproject = true;

  disabled = pythonOlder "3.12";

  src = fetchFromGitHub {
    owner = "foreca-dev";
    repo = "pyforeca";
    tag = "v${finalAttrs.version}";
    hash = "sha256-njOxGhr5EvwQyjjejjs9CTmDmKtRmwkqm853i7KkbQM=";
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
