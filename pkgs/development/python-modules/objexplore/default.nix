{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  blessed,
  rich,
  pytestCheckHook,
  pandas,
}:

buildPythonPackage (finalAttrs: {
  pname = "objexplore";
  version = "1.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kylepollina";
    repo = "objexplore";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dd4ByjSKikYQuegM0VBECzq87Wi1a5IH3PS3AX4dxVQ=";
  };

  pythonRelaxDeps = [
    "blessed"
    "rich"
  ];

  build-system = [ hatchling ];

  dependencies = [
    blessed
    rich
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pandas
  ];

  pythonImportsCheck = [
    "objexplore"
    "objexplore.cached_object"
    "objexplore.explorer"
    "objexplore.filter"
    "objexplore.help_layout"
    "objexplore.objexplore"
    "objexplore.overview"
    "objexplore.stack"
    "objexplore.utils"
  ];

  meta = {
    description = "Terminal UI to interactively inspect and explore Python objects";
    changelog = "https://github.com/kylepollina/objexplore/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    homepage = "https://github.com/kylepollina/objexplore";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      pbsds
      sigmanificient
    ];
  };
})
