{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  backoff,
  yarl,
  aresponses,
  pytest-asyncio,
  pytest9_1CheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiomodernforms";
  version = "0.3.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "wonderslug";
    repo = "aiomodernforms";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kLebIcnNOj9XrP7yc5eH7vMd61s5S/JhgPmB60xoRpU=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    backoff
    yarl
  ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    pytest9_1CheckHook
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "aiomodernforms" ];

  meta = {
    changelog = "https://github.com/wonderslug/aiomodernforms/releases/tag/${finalAttrs.src.tag}";
    description = "Asynchronous Python client for Modern Forms fans";
    homepage = "https://github.com/wonderslug/aiomodernforms";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
