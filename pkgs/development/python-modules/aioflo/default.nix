{
  lib,
  aiohttp,
  aresponses,
  buildPythonPackage,
  fetchFromGitHub,
  poetry-core,
  pytest-aiohttp,
  pytest-asyncio,
  pytest9_1CheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "aioflo";
  version = "2026.09.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bachya";
    repo = "aioflo";
    tag = finalAttrs.version;
    hash = "sha256-tyNZcQIr50rXMZiBZSWKRqvro7xW6wlqmCd61mXDLu4=";
  };

  build-system = [ poetry-core ];

  dependencies = [ aiohttp ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    aresponses
    pytest-aiohttp
    pytest-asyncio
    pytest9_1CheckHook
  ];

  pythonImportsCheck = [ "aioflo" ];

  meta = {
    description = "Python library for Flo by Moen Smart Water Detectors";
    homepage = "https://github.com/bachya/aioflo";
    changelog = "https://github.com/bachya/aioflo/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
