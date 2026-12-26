{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  flask,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "flask-themes2";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sysr-q";
    repo = "flask-themes2";
    tag = finalAttrs.version;
    hash = "sha256-R0+ebog9sh6EnB/pWm3mfDV9EjuC1F4EYhjEbyI8BKI=";
  };

  build-system = [ flit-core ];

  dependencies = [ flask ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "flask_themes2" ];

  meta = {
    description = "Easily theme your Flask app";
    homepage = "https://github.com/sysr-q/flask-themes2";
    changelog = "https://github.com/sysr-q/flask-themes2/blob/${finalAttrs.src.tag}/CHANGES.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ darshancode2005 ];
  };
})
