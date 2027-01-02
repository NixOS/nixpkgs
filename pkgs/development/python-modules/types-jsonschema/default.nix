{
  lib,
  buildPythonPackage,
  fetchPypi,
  nix-update-script,
  referencing,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "types-jsonschema";
  version = "4.26.0.20261224";
  pyproject = true;

  src = fetchPypi {
    pname = "types_jsonschema";
    inherit (finalAttrs) version;
    hash = "sha256-MhdA4xgDW5Mh3S7v+I5DFMHIzO3MfzOfYBI5Tu/lRi8=";
  };

  build-system = [ setuptools ];

  dependencies = [ referencing ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Typing stubs for jsonschema";
    homepage = "https://github.com/python/typeshed";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
