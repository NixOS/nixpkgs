{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchFromGitHub,
  pillow,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "aioslimproto";
  version = "3.7.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "music-assistant";
    repo = "aioslimproto";
    tag = finalAttrs.version;
    hash = "sha256-sNAdbQM6okks7bOz5gP3FN9vJvhWNSGjCMXftvGEd2M=";
  };

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    pillow
  ];

  nativeCheckInputs = [
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "aioslimproto" ];

  meta = {
    description = "Module to control Squeezebox players";
    homepage = "https://github.com/music-assistant/aioslimproto";
    changelog = "https://github.com/music-assistant/aioslimproto/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
