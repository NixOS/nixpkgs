{
  lib,
  aiohttp,
  async-timeout,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyemby";
  version = "1.12";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mezz64";
    repo = "pyemby";
    tag = finalAttrs.version;
    hash = "sha256-RsrcMn9cp2JjNjI6liiIZEfHfAChQGuQYhC6BMiwvCc=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    async-timeout
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "pyemby" ];

  meta = {
    description = "Python library to interface with the Emby API";
    homepage = "https://github.com/mezz64/pyemby";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
