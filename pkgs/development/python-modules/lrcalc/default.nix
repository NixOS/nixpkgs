{
  lib,
  fetchPypi,
  buildPythonPackage,
  setuptools,
  cython,
  pkg-config,
  lrcalc,
}:

buildPythonPackage (finalAttrs: {
  pname = "lrcalc";
  version = "2.1";
  format = "pyproject";

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "lrcalc";
    hash = "sha256-46BQmu2kh7QSs5GlLoF8o2tcBjqDBeCf1U1TJZ3Wqqk=";
  };

  nativeBuildInputs = [
    setuptools
    cython
    pkg-config
  ];

  buildInputs = [ lrcalc ];

  pythonImportsCheck = [ "lrcalc" ];

  meta = {
    description = "Littlewood-Richardson Calculator bindings";
    homepage = "https://sites.math.rutgers.edu/~asbuch/lrcalc/";
    teams = [ lib.teams.sage ];
    license = lib.licenses.gpl3;
  };
})
