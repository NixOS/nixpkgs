{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  nix-update-script,
  pytestCheckHook,
  setuptools,
  wheel,
}:

buildPythonPackage (finalAttrs: {
  pname = "scad-format";
  version = "1.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ashleyharris-maptek-com-au";
    repo = "scad-format";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AKcIU1IqTjff0MlaOCfLpmnwiogCn7BfL3IXDUot4vo=";
  };

  build-system = [
    setuptools
    wheel
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "scad_format"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Code formatter for OpenSCAD files, similar to clang-format";
    homepage = "https://github.com/ashleyharris-maptek-com-au/scad-format";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jfly ];
  };
})
