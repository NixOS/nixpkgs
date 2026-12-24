{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  pdm-backend,

  # dependencies
  annotated-doc,
  opentelemetry-api,
  starlette,
  pydantic,
  typing-extensions,
  typing-inspection,

  # tests
  anyio,
  a2wsgi,
  dirty-equals,
  flask,
  httpx2,
  inline-snapshot,
  logfire,
  pwdlib,
  pyjwt,
  pytest-xdist,
  pytest-timeout,
  pytestCheckHook,
  sentry-sdk,

  # optional-dependencies
  fastapi-cli,
  gitMinimal,
  httpx,
  jinja2,
  itsdangerous,
  python-multipart,
  pyyaml,
  email-validator,
  uvicorn,
  pydantic-settings,
  pydantic-extra-types,
  opentelemetry-sdk,
  opentelemetry-exporter-otlp-proto-http,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastapi";
  version = "0.162.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fastapi";
    repo = "fastapi";
    tag = finalAttrs.version;
    hash = "sha256-SGTilW+Y6KZ+xHHdpeZbL3dFX5WfecD5yPDmX+K0UA8=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'timeout = "20"' 'timeout = 20.0'
  '';

  build-system = [ pdm-backend ];

  dependencies = [
    annotated-doc
    opentelemetry-api
    starlette
    pydantic
    typing-extensions
    typing-inspection
  ];

  pythonRelaxDeps = [
    "opentelemetry-api"
  ];

  optional-dependencies = {
    all = [
      fastapi-cli
      httpx
      jinja2
      python-multipart
      itsdangerous
      pyyaml
      email-validator
      uvicorn
      pydantic-settings
      pydantic-extra-types
      opentelemetry-sdk
      opentelemetry-exporter-otlp-proto-http
    ]
    ++ fastapi-cli.optional-dependencies.standard
    ++ uvicorn.optional-dependencies.standard;
    opentelemetry = [
      opentelemetry-sdk
      opentelemetry-exporter-otlp-proto-http
    ];
    standard = [
      fastapi-cli
      # FIXME package fastar
      httpx
      jinja2
      python-multipart
      email-validator
      uvicorn
      pydantic-settings
      pydantic-extra-types
    ]
    ++ fastapi-cli.optional-dependencies.standard
    ++ uvicorn.optional-dependencies.standard;
    standard-no-fastapi-cloud-cli = [
      fastapi-cli
      httpx
      jinja2
      python-multipart
      email-validator
      uvicorn
      pydantic-settings
      pydantic-extra-types
    ]
    ++ fastapi-cli.optional-dependencies.standard-no-fastapi-cloud-cli
    ++ uvicorn.optional-dependencies.standard;
  };

  nativeCheckInputs = [
    a2wsgi
    anyio
    a2wsgi
    dirty-equals
    flask
    gitMinimal
    httpx2
    inline-snapshot
    logfire
    pwdlib
    pyjwt
    pytestCheckHook
    pytest-xdist
    pytest-timeout
    sentry-sdk
  ]
  ++ anyio.optional-dependencies.trio
  ++ finalAttrs.finalPackage.passthru.optional-dependencies.all;

  # Telemetry tests start an OTLP collector on 127.0.0.1.
  __darwinAllowLocalNetworking = true;

  disabledTests = [
    # Coverage test
    "test_fastapi_cli"
    # Infinite recursion with opentelemetry-instrumentation-fastapi
    "test_background_task_integrations"
    "test_current_contrib"
    "test_current_logfire"
  ];

  disabledTestPaths = [
    # Don't test docs and examples
    "docs_src"
    "tests/test_tutorial"
    # Infinite recursion with strawberry-graphql
    "tests/test_tutorial/test_graphql/test_tutorial001.py"
  ];

  pythonImportsCheck = [ "fastapi" ];

  meta = {
    changelog = "https://github.com/fastapi/fastapi/releases/tag/${finalAttrs.src.tag}";
    description = "Web framework for building APIs";
    homepage = "https://github.com/fastapi/fastapi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      booxter
      wd15
    ];
  };
})
