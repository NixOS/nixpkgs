{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "types-tabulate";
  version = "0.10.0.20261217";
  pyproject = true;

  src = fetchPypi {
    pname = "types_tabulate";
    inherit (finalAttrs) version;
    hash = "sha256-aW1qWwWfsKIgNYVWhHt6Rgv8cJYmUteBePIuLLdRsws=";
  };

  build-system = [ setuptools ];

  # Module doesn't have tests
  doCheck = false;

  pythonImportsCheck = [ "tabulate-stubs" ];

  meta = {
    description = "Typing stubs for tabulate";
    homepage = "https://github.com/python/typeshed";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jpetrucciani ];
  };
})
