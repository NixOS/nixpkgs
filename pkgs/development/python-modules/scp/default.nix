{
  lib,
  buildPythonPackage,
  fetchPypi,
  paramiko,
  python,
}:

buildPythonPackage rec {
  pname = "scp";
  version = "0.16.1";
  format = "setuptools";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-PysmC/m9TCtoV/aXodfo7cJvpWkoK3cCfoSd/h5IWAo=";
  };

  propagatedBuildInputs = [ paramiko ];

  checkPhase = ''
    SCPPY_PORT=10022 ${python.interpreter} test.py
  '';

  #The Pypi package doesn't include the test
  doCheck = false;

  pythonImportsCheck = [ "scp" ];

  meta = {
    homepage = "https://github.com/jbardin/scp.py";
    description = "SCP module for paramiko";
    license = lib.licenses.lgpl21Only;
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ xnaveira ];
=======
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ xnaveira ];
=======
    maintainers = [ ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    maintainers = [ ];
=======
    maintainers = with lib.maintainers; [ xnaveira ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
}
