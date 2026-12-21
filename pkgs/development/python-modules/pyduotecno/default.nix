{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  yarl,
}:

buildPythonPackage rec {
  pname = "pyduotecno";
  version = "2026.12.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Cereal2nd";
    repo = "pyDuotecno";
    tag = version;
    hash = "sha256-t0/CIo2vqhyUM2yLzxAAzk8f39n9taGwEZSTOfJr2XU=";
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    yarl
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "duotecno" ];

  meta = {
    description = "Module to interact with Duotecno IP interfaces";
    homepage = "https://github.com/Cereal2nd/pyDuotecno";
    changelog = "https://github.com/Cereal2nd/pyDuotecno/releases/tag/${version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
}
