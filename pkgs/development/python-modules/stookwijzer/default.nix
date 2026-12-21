{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  pillow,
  pytz,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "stookwijzer";
  version = "1.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fwestenberg";
    repo = "stookwijzer";
    tag = "v${version}";
    hash = "sha256-cUij74Fz/Xf8dxXwytrfafhJFGe9s9FUVeFfQmZxxEs=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    pillow
    pytz
  ];

  pythonImportsCheck = [ "stookwijzer" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/fwestenberg/stookwijzer/releases/tag/${src.tag}";
    description = "Python package for the Stookwijzer API";
    homepage = "https://github.com/fwestenberg/stookwijzer";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
