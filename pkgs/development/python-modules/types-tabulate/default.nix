{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "types-tabulate";
  version = "0.10.0.20261223";
  pyproject = true;

  src = fetchPypi {
    pname = "types_tabulate";
    inherit (finalAttrs) version;
    hash = "sha256-2YrdwxXaVYtE43JLZc2n1fmcS9NwAd4cgxRJ9eTbEzY=";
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
