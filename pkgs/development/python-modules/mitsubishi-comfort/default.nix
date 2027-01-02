{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  aioresponses,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "mitsubishi-comfort";
  version = "0.6.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nikolairahimi";
    repo = "mitsubishi-comfort";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6Z+2U/9i5Pjcm/SzKIRK+j/nrsW3gstG3aIsk1APmqI=";
  };

  build-system = [ setuptools ];

  dependencies = [ aiohttp ];

  nativeCheckInputs = [
    aioresponses
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "mitsubishi_comfort" ];

  meta = {
    description = "Async Python library for Mitsubishi minisplit control via Kumo Cloud and local API";
    homepage = "https://github.com/nikolairahimi/mitsubishi-comfort";
    changelog = "https://github.com/nikolairahimi/mitsubishi-comfort/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
