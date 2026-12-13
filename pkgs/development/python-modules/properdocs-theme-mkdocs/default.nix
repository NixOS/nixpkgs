{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,
  setuptools,

  # dependencies
  babel,
}:

buildPythonPackage (finalAttrs: {
  pname = "properdocs-theme-mkdocs";
  version = "1.6.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "properdocs";
    repo = "properdocs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ACEgR9oNMPEDMLxeSJhNO7dJZBpTOiusfpE7XaXuztE=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/properdocs-theme-mkdocs";

  build-system = [
    hatchling
    setuptools
  ];

  pythonRemoveDeps = [
    # circular dependency
    "properdocs"
  ];

  dependencies = [
    babel
  ];

  pythonImportsCheck = [
    "properdocs_theme_mkdocs"
  ];

  # No tests
  doCheck = false;

  meta = {
    changelog = "https://github.com/ProperDocs/properdocs/releases/tag/${finalAttrs.src.tag}";
    description = "'mkdocs' theme for ProperDocs, originally made for MkDocs";
    homepage = "https://github.com/properdocs/properdocs";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ drupol ];
  };
})
