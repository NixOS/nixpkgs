{
  lib,
  buildPythonPackage,
  fetchPypi,
  pytestCheckHook,
  uv-build,
}:

buildPythonPackage rec {
  pname = "pyvcd";
  version = "0.5.2";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-O+DgFduRkas4m28L9dhtZl02yNkDqcny14GOyAbkMYc=";
  };

  build-system = [ uv-build ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "vcd" ];

  meta = {
    description = "Python package for writing Value Change Dump (VCD) files";
    homepage = "https://github.com/SanDisk-Open-Source/pyvcd";
    changelog = "https://github.com/SanDisk-Open-Source/pyvcd/blob/${version}/CHANGELOG.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sb0 ];
  };
}
