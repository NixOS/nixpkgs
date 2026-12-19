{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  gherkin-official,
  mako,
  packaging,
  parse,
  parse-type,
  pytest,
  pytestCheckHook,
  typing-extensions,
  uv-build,
}:

buildPythonPackage rec {
  pname = "pytest-bdd";
  version = "9.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytest-dev";
    repo = "pytest-bdd";
    tag = version;
    hash = "sha256-/Pl3xaomdl5CnvWLZVT0NOgocDuzpeI1jJBQO9i2G5A=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'uv_build>=0.12.13,<0.13.0' uv_build
  '';

  build-system = [ uv-build ];

  buildInputs = [ pytest ];

  dependencies = [
    gherkin-official
    mako
    packaging
    parse
    parse-type
    typing-extensions
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  preCheck = ''
    export PATH=$PATH:$out/bin
  '';

  pythonImportsCheck = [ "pytest_bdd" ];

  meta = {
    description = "BDD library for the pytest";
    homepage = "https://github.com/pytest-dev/pytest-bdd";
    changelog = "https://github.com/pytest-dev/pytest-bdd/blob/${version}/CHANGES.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jm2dev ];
    mainProgram = "pytest-bdd";
  };
}
