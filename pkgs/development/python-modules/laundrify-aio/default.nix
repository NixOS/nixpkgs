{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  pyjwt,
}:

buildPythonPackage rec {
  pname = "laundrify-aio";
  version = "1.2.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "laundrify";
    repo = "laundrify-pypi";
    tag = "v${version}";
    hash = "sha256-qGF8wcFomTI2dht6Cy77rojw+x9Tf63kzDS7XA+KTNs=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    pyjwt
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "laundrify_aio" ];

  meta = {
    description = "Module to communicate with the laundrify API";
    homepage = "https://github.com/laundrify/laundrify-pypi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
