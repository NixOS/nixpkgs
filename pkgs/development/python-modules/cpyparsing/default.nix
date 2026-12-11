{
  lib,
  buildPythonPackage,
  fetchPypi,
  cython,
  pexpect,
  python,
  setuptools,
}:

buildPythonPackage rec {
  pname = "cpyparsing";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.4.7.2.4.4";
=======
<<<<<<< HEAD
  version = "2.4.7.2.4.4";
=======
  version = "2.4.7.2.4.9";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.4.7.2.4.9";
=======
  version = "2.4.7.2.4.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-NymuetfjYzg1NjjNlHWAslAQ92RsqLjo1fXFZXceSsc=";
=======
<<<<<<< HEAD
    hash = "sha256-NymuetfjYzg1NjjNlHWAslAQ92RsqLjo1fXFZXceSsc=";
=======
    hash = "sha256-U6Az3vPdVx31fwoJYIPGPqUK2tetUP/DDdYpMz/47hQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-U6Az3vPdVx31fwoJYIPGPqUK2tetUP/DDdYpMz/47hQ=";
=======
    hash = "sha256-NymuetfjYzg1NjjNlHWAslAQ92RsqLjo1fXFZXceSsc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cython
    setuptools
  ];

  nativeCheckInputs = [ pexpect ];

  checkPhase = ''
    ${python.interpreter} tests/cPyparsing_test.py
  '';

  pythonImportsCheck = [ "cPyparsing" ];

  meta = {
    description = "Cython PyParsing implementation";
    homepage = "https://github.com/evhub/cpyparsing";
    changelog = "https://github.com/evhub/cpyparsing/releases/tag/v${version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fabianhjr ];
  };
}
