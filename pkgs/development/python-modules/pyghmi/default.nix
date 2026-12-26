{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  cryptography,
  python-dateutil,
  pbr,
  coverage,
  oslotest,
  stestrCheckHook,
}:

buildPythonPackage rec {
  pname = "pyghmi";
  version = "1.6.20";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-W2aY32LjRfoZ5h6BHUFpK57xUvJ5Ujz8Y/PpVfRbHJ8=";
  };

  build-system = [
    pbr
    setuptools
  ];

  dependencies = [
    cryptography
    python-dateutil
  ];

  nativeCheckInputs = [
    coverage
    oslotest
    stestrCheckHook
  ];

  pythonImportsCheck = [ "pyghmi" ];

  meta = {
    description = "Pure Python (mostly IPMI) server management library";
    homepage = "https://opendev.org/x/pyghmi/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ codgician ];
  };
}
