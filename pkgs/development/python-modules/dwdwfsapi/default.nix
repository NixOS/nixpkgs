{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  requests,
  ciso8601,
}:

buildPythonPackage (finalAttrs: {
  pname = "dwdwfsapi";
  version = "1.3.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-f9msq50oVjnH7nmYFlWsWrTACj/EdZsN0uKYBpArzNA=";
  };

  build-system = [ hatchling ];

  dependencies = [
    requests
    ciso8601
  ];

  # All tests require network access
  doCheck = false;

  pythonImportsCheck = [ "dwdwfsapi" ];

  meta = {
    description = "Python client to retrieve data provided by DWD via their geoserver WFS API";
    homepage = "https://github.com/stephan192/dwdwfsapi";
    changelog = "https://github.com/stephan192/dwdwfsapi/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
  };
})
