{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  click,
  colorama,
  ghp-import,
  importlib-metadata,
  jinja2,
  markdown,
  markupsafe,
  packaging,
  pathspec,
  platformdirs,
  pyyaml,
  pyyaml-env-tag,
  watchdog,
  babel,

  # tests
  mock,
  properdocs-theme-mkdocs,
  properdocs-theme-readthedocs,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "properdocs";
  version = "1.6.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ProperDocs";
    repo = "properdocs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ACEgR9oNMPEDMLxeSJhNO7dJZBpTOiusfpE7XaXuztE=";
  };

  build-system = [ hatchling ];

  dependencies = [
    click
    colorama
    ghp-import
    importlib-metadata
    jinja2
    markdown
    markupsafe
    packaging
    pathspec
    platformdirs
    pyyaml
    pyyaml-env-tag
    watchdog
  ];

  optional-dependencies = {
    i18n = [ babel ];
  };

  pythonImportsCheck = [
    "properdocs"
  ];

  nativeCheckInputs = [
    mock
    properdocs-theme-mkdocs
    properdocs-theme-readthedocs
    pytestCheckHook
    versionCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pytestFlags = [
    "--override-ini=python_files=*tests.py"
  ];

  enabledTestPaths = [ "properdocs" ];

  disabledTestPaths = [
    # Issue with pytest
    "properdocs/tests/livereload_tests.py"
  ];

  meta = {
    description = "Static site generator";
    homepage = "https://github.com/ProperDocs/properdocs";
    changelog = "https://github.com/ProperDocs/properdocs/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "properdocs";
  };
})
