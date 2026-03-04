{
  lib,
  buildPythonPackage,
  fetchPypi,
  cython,
  numpy,
  scipopt-scip,
  setuptools,
}:

buildPythonPackage rec {
  pname = "pyscipopt";
  version = "6.4.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-VMuFHVvl7qubll9HP7qgt+pPc+7rW0AUQJShdbDfhY8=";
  };

  build-system = [
    cython
    setuptools
  ];

  dependencies = [ numpy ];

  buildInputs = [ scipopt-scip ];

  pythonImportsCheck = [ "pyscipopt" ];

  meta = {
    description = "Python interface and modeling environment for SCIP";
    homepage = "https://github.com/scipopt/PySCIPOpt";
    changelog = "https://github.com/scipopt/PySCIPOpt/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kilianar ];
  };
}
