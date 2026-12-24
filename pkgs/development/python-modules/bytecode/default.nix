{
  buildPythonPackage,
  hatch-vcs,
  hatchling,
  fetchFromGitHub,
  lib,
  pytestCheckHook,
  setuptools-scm,
}:

buildPythonPackage rec {
  pname = "bytecode";
  version = "0.19.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "MatthieuDartiailh";
    repo = "bytecode";
    tag = version;
    hash = "sha256-ww0pRh+W94ZP5t0aqbjWeRtkh7EgDJxBqs+ghZA5GAo=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "bytecode" ];

  meta = {
    homepage = "https://bytecode.readthedocs.io";
    description = "Python module to generate and modify bytecode";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ raboof ];
  };
}
