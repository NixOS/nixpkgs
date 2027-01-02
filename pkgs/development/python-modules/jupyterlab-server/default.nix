{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  babel,
  jinja2,
  json5,
  jsonschema,
  jupyter-server,
  packaging,
  requests,

  # optional-dependencies
  openapi-core,
  ruamel-yaml,

  # tests
  pytest-jupyter,
  pytest-timeout,
  pytestCheckHook,
  requests-mock,
  strict-rfc3339,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "jupyterlab-server";
  version = "2.29.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jupyterlab";
    repo = "jupyterlab_server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YKNvS7WuN4oWSVJd/vRJ3p8++6eqfU81YjqrTSmLBuw=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    babel
    jinja2
    json5
    jsonschema
    jupyter-server
    packaging
    requests
  ];

  optional-dependencies = {
    openapi = [
      openapi-core
      ruamel-yaml
    ];
  };

  pythonImportsCheck = [ "jupyterlab_server" ];

  nativeCheckInputs = [
    pytest-jupyter
    pytest-timeout
    pytestCheckHook
    requests-mock
    strict-rfc3339
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.openapi;

  disabledTestPaths = [
    # require optional language pack packages for tests
    "tests/test_translation_api.py"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Set of server components for JupyterLab and JupyterLab like applications";
    homepage = "https://github.com/jupyterlab/jupyterlab_server";
    changelog = "https://github.com/jupyterlab/jupyterlab_server/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    teams = [ lib.teams.jupyter ];
  };
})
