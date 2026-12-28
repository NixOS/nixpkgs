{
  lib,
  buildPythonPackage,
  fetchPypi,
  numpy,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "potracer";
  version = "0.0.4";
  format = "setuptools";

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-MsvbmERGBmvPvotgAUKlS5D6baJ0tpIZRzIF1uTAlxM=";
  };

  build-system = [ setuptools ];

  dependencies = [ numpy ];

  pythonImportsCheck = [ "potrace" ];

  meta = {
    description = "Pure Python port of Potrace";
    homepage = "https://github.com/tatarize/potrace";
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.gildrb ];
  };
})
