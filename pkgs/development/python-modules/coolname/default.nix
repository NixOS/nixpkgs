{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
}:

buildPythonPackage rec {
  pname = "coolname";
  version = "5.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "alexanderlukanin13";
    repo = "coolname";
    tag = version;
    hash = "sha256-ptBD5Md0IYJlcM8vwb4JcmilSStTUuXDXBDRemoMaOk=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools==80.10.1" "setuptools" \
      --replace-fail "setuptools-scm==9.2.2" "setuptools-scm"
  '';

  build-system = [
    setuptools
    setuptools-scm
  ];

  pythonImportsCheck = [
    "coolname"
  ];

  # Tests require coolname.data to be packaged
  doCheck = false;

  meta = {
    description = "Random Name and Slug Generator";
    homepage = "https://github.com/alexanderlukanin13/coolname";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ happysalada ];
  };
}
