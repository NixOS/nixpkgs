{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "keeper-mlkem";
  version = "1.0.2";
  pyproject = true;

  # no public source repository
  src = fetchPypi {
    pname = "keeper_mlkem";
    inherit (finalAttrs) version;
    hash = "sha256-UvRy3yx+vK1kdwzfvBMhu0AUAJ7DL3MaP6oq/Uhw2Dc=";
  };

  build-system = [ setuptools ];

  # sdist ships no tests
  doCheck = false;

  pythonImportsCheck = [
    "mlkem"
    "mlkem.fastmath"
  ];

  meta = {
    description = "Fast ML-KEM (FIPS 203) implementation with C extensions";
    homepage = "https://pypi.org/project/keeper-mlkem/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ delafthi ];
  };
})
