{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  twisted,
  qtpy,
  pyqt6,
}:

buildPythonPackage (finalAttrs: {
  pname = "qreactor-unstable";
  version = "0.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "frmdstryr";
    repo = "qt-reactor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VLd7iOfA5SKjLwL/89BpPamqK7GQf7F2JscxZQI/CE4=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    twisted
    qtpy
  ];

  nativeCheckInputs = [ pyqt6 ];

  pythonImportsCheck = [ "qreactor" ];

  meta = {
    homepage = "https://github.com/frmdstryr/qt-reactor";
    description = "Twisted and PyQt5/qtpy eventloop integration base";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ raboof ];
  };
})
