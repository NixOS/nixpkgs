{
  lib,
  buildPythonPackage,
  python,
  fetchPypi,
  pari,
  pkg-config,
  gmp,
  meson-python,
  cython,
  cysignals,
  pytest,

  # Reverse dependency
  sage,
}:

buildPythonPackage rec {
  pname = "cypari2";
  # upgrade may break sage, please test the sage build or ping the sage team on upgrade
  version = "2.2.9";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-kvWvcR/AcP7IT96KQlFnAFqD4OoHaGw2xNKsjK/gic8=";
  };

  build-system = [
    meson-python
    cython
    cysignals
  ];

  nativeBuildInputs = [
    pari
    pkg-config
  ];

  nativeCheckInputs = [
    pytest
  ];

  buildInputs = [
    gmp
    pari
  ];

  checkPhase = ''
    test -f "$out/${python.sitePackages}/cypari2/auto_paridecl.pxd"
    make check
  '';

  passthru.tests = {
    inherit sage;
  };

  meta = {
    description = "Cython bindings for PARI";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.sage ];
    homepage = "https://github.com/sagemath/cypari2";
  };
}
