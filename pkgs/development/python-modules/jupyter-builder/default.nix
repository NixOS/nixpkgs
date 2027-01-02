{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,
  hatch-nodejs-version,

  # dependencies
  traitlets,
  jupyter-core,

  # tests
  copier,
  jsonschema,
  nodejs,
  pytestCheckHook,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "jupyter-builder";
  version = "1.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jupyterlab";
    repo = "jupyter-builder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-80s6CopYpvKkTquDw/zra82DeYRxBsBBhhhQE4P6F84=";
  };

  build-system = [
    hatchling
    hatch-nodejs-version
  ];

  dependencies = [
    traitlets
    jupyter-core
  ];

  nativeCheckInputs = [
    copier
    jsonschema
    nodejs
    pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = [
    # Require internet access
    "tests/test_tpl.py"
  ];

  meta = {
    description = "Build tools for JupyterLab";
    homepage = "https://github.com/jupyterlab/jupyter-builder";
    changelog = "https://github.com/jupyterlab/jupyter-builder/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    teams = [ lib.teams.jupyter ];
    mainProgram = "jupyter-builder";
  };
})
