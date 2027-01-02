{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pyyaml,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "wapiti-swagger";
  version = "0.3.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "wapiti-scanner";
    repo = "wapiti_swagger";
    tag = finalAttrs.version;
    hash = "sha256-QE0XFU2sxmXc/2kUxtADyrlMzF7u5GrpMuDYybAJ5qM=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    pyyaml
  ];

  pythonImportsCheck = [ "wapiti_swagger" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "Library for parsing and generating request bodies from Swagger/OpenAPI specifications";
    homepage = "https://github.com/wapiti-scanner/wapiti_swagger";
    changelog = "https://github.com/wapiti-scanner/wapiti_swagger/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
