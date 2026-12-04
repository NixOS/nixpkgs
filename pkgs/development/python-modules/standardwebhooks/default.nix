{
  lib,
  attrs,
  buildPythonPackage,
  deprecated,
  fetchPypi,
  hatchling,
  httpx,
  python-dateutil,
  types-deprecated,
  types-python-dateutil,
}:

buildPythonPackage (finalAttrs: {
  pname = "standardwebhooks";
  version = "1.4.1";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-kfS9kvz46TMjlTk21N1QpNlwUK7HQQvEjzCU41B+Kx8=";
  };

  build-system = [ hatchling ];

  dependencies = [
    attrs
    deprecated
    httpx
    python-dateutil
    types-deprecated
    types-python-dateutil
  ];

  # Tests are no shipped
  doCheck = false;

  pythonImportsCheck = [ "standardwebhooks" ];

  meta = {
    description = "Standard Webhooks";
    homepage = "https://pypi.org/project/standardwebhooks/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
