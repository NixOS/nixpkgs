{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pymodbus,
  setuptools,
}:

buildPythonPackage rec {
  pname = "pysmarty2";
  version = "0.10.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "martinssipenko";
    repo = "pysmarty2";
    tag = "v${version}";
    hash = "sha256-iroW9UYYHAyKqD67P3OoVuYjSxyamuz6R3GLrYOoq8E=";
  };

  build-system = [ setuptools ];

  dependencies = [ pymodbus ];

  # Package has no tests
  doCheck = false;

  pythonImportsCheck = [ "pysmarty2" ];

  meta = {
    description = "Python API for Salda Smarty Modbus TCP";
    homepage = "https://github.com/martinssipenko/pysmarty2";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
}
