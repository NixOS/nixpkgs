{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  setuptools-scm,
  wheel,
}:

buildPythonPackage rec {
  pname = "xlsx2csv";
  version = "0.8.8";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-43kx/GzbRLtV/P6or/0ytLwA60yO7q2O4Y6OvaHsl9E=";
  };

  nativeBuildInputs = [
    setuptools
    setuptools-scm
    wheel
  ];

  meta = {
    homepage = "https://github.com/dilshod/xlsx2csv";
    description = "Convert xlsx to csv";
    mainProgram = "xlsx2csv";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ jb55 ];
  };
}
