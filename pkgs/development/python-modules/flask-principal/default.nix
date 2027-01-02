{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flask,
  flit-core,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "flask-principal";
  version = "0.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pallets-eco";
    repo = "flask-principal";
    tag = version;
    hash = "sha256-macg0+NJSJlhvWA3T7eYF/xXDA4VgzHL7/4IONWLej8=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
    --replace-fail 'author = [{ name = "Ali Afshar" }]' 'authors = [{ name = "Ali Afshar" }]' \
    --replace-fail 'requires = ["flit_core<4"]' 'requires = ["flit_core"]'
  '';

  build-system = [ flit-core ];

  dependencies = [
    flask
  ];

  pythonImportsCheck = [ "flask_principal" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    homepage = "http://packages.python.org/Flask-Principal/";
    changelog = "https://github.com/pallets-eco/flask-principal/blob/${src.tag}/CHANGES";
    description = "Identity management for flask";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
