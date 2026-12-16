{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "types-retry";
  version = "0.9.9.20261202";
  pyproject = true;

  src = fetchPypi {
    pname = "types_retry";
    inherit (finalAttrs) version;
    hash = "sha256-PDQFhEAA+FQ0apir/+kk0MRRgHKs9LDKIxI6UBV4Wp8=";
  };

  build-system = [ setuptools ];

  # Modules doesn't have tests
  doCheck = false;

  pythonImportsCheck = [ "retry-stubs" ];

  meta = {
    description = "Typing stubs for retry";
    homepage = "https://github.com/python/typeshed";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
