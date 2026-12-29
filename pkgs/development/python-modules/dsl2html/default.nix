{
  lib,
  buildPythonPackage,
  fetchPypi,

  setuptools,
}:

buildPythonPackage rec {
  pname = "dsl2html";
  version = "1.0.1";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-sPTdEpSdoMOa4LVqQnNLevmwi1WVnMlQfe3RdCJ/tU4=";
  };

  build-system = [ setuptools ];

  pythonImportsCheck = [ "dsl" ];

  meta = {
    description = "Python module for converting DSL dictionary texts into HTML";
    homepage = "https://github.com/Crissium/python-dsl";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ vizid ];
  };
}
