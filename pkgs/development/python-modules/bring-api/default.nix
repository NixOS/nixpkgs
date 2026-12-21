{
  lib,
  aiohttp,
  aioresponses,
  buildPythonPackage,
  fetchFromGitHub,
  mashumaro,
  orjson,
  paho-mqtt,
  pytest-asyncio,
  pytestCheckHook,
  python-dotenv,
  setuptools,
  syrupy_5,
}:

buildPythonPackage (finalAttrs: {
  pname = "bring-api";
  version = "1.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "miaucl";
    repo = "bring-api";
    tag = finalAttrs.version;
    hash = "sha256-TJXnJkJNSIYSqw2tcmbS4J6OgACuiyn9b7tO8AJYYAk=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    mashumaro
    paho-mqtt
    orjson
  ];

  nativeCheckInputs = [
    aioresponses
    pytest-asyncio
    pytestCheckHook
    python-dotenv
    syrupy_5
  ];

  pythonImportsCheck = [ "bring_api" ];

  meta = {
    description = "Module to access the Bring! shopping lists API";
    homepage = "https://github.com/miaucl/bring-api";
    changelog = "https://github.com/miaucl/bring-api/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
