{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  bokeh,
  pyserial,
  rpyc,
  textual,
}:

buildPythonPackage rec {
  pname = "ruida-pa";
  version = "0.24.0";
  pyproject = true;

  src = fetchPypi {
    pname = "ruida_pa";
    inherit version;
    hash = "sha256-DCCLOkK+xQzbrM/BShGod39ezb4I8fAx1UKiN5TNZzs=";
  };

  build-system = [ setuptools ];

  dependencies = [
    bokeh
    pyserial
    rpyc
    textual
  ];

  pythonImportsCheck = [ "ruida_pa" ];

  meta = {
    description = "Analyzer for the binary Ruida CNC controller protocol";
    homepage = "https://github.com/StevenIsaacs/ruida-pa";
    license = lib.licenses.mit;
    mainProgram = "rpa";
    maintainers = with lib.maintainers; [ kanagawamarcos ];
  };
}
