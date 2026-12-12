{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  python-dateutil,
}:

buildPythonPackage rec {
  pname = "tcxfile";
  version = "1.0.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tcgoetz";
    repo = "tcx";
    tag = "v${version}";
    hash = "sha256-r95EjUoUcZlOXn/wCbo4YKd3JjlVOLUn8iZcs/Dq40s=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    python-dateutil
  ];

  # cannot run built in tests as they lack data files

  pythonImportsCheck = [ "tcxfile" ];

  meta = {
    description = "Python library to read and write Tcx files";
    license = lib.licenses.gpl2Only;
    homepage = "https://github.com/tcgoetz/tcx";
    maintainers = with lib.maintainers; [ ethancedwards8 ];
  };
}
