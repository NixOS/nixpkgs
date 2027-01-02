{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  requests,
}:

buildPythonPackage (finalAttrs: {
  pname = "venstarcolortouch";
  version = "0.23";
  pyproject = true;

  src = fetchPypi {
    pname = "venstarcolortouch";
    inherit (finalAttrs) version;
    hash = "sha256-zh8dGMasUq/w4uUgrGeh2dbf/NW8N60McDLkpAk8/Ko=";
  };

  build-system = [ setuptools ];

  dependencies = [ requests ];

  # Project has no tests
  doCheck = false;

  pythonImportsCheck = [ "venstarcolortouch" ];

  meta = {
    description = "Python interface for Venstar ColorTouch thermostats Resources";
    homepage = "https://github.com/hpeyerl/venstar_colortouch";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
