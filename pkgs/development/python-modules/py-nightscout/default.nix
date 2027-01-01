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
}:

buildPythonPackage rec {
  pname = "py-nightscout";
  version = "1.3.4";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "marciogranzotto";
    repo = "py-nightscout";
    rev = "v${version}";
    hash = "sha256-byjGTQ6fTeTNTmat8YwMUljV2NPqHJgjMMwUQkxXMQs=";
  };

  propagatedBuildInputs = [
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
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
