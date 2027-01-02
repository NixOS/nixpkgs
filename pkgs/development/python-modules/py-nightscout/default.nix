{
  lib,
  aiohttp,
  aioresponses,
  buildPythonPackage,
  fetchFromGitHub,
  pytest-asyncio,
  pytestCheckHook,
  python-dateutil,
  pytz,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "py-nightscout";
  version = "1.3.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "marciogranzotto";
    repo = "py-nightscout";
    tag = "v${finalAttrs.version}";
    hash = "sha256-byjGTQ6fTeTNTmat8YwMUljV2NPqHJgjMMwUQkxXMQs=";
  };

  build-system = [ setuptools ];

  dependencies = [
    python-dateutil
    pytz
    aiohttp
  ];

  nativeCheckInputs = [
    aioresponses
    pytestCheckHook
    pytest-asyncio
  ];

  pythonImportsCheck = [ "py_nightscout" ];

  meta = {
    description = "Python library that provides an interface to Nightscout";
    homepage = "https://github.com/marciogranzotto/py-nightscout";
    changelog = "https://github.com/marciogranzotto/py-nightscout/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
