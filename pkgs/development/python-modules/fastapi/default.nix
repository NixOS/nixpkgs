{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  pdm-backend,

  # dependencies
  annotated-doc,
  anyio,
  opentelemetry-api,
  starlette,
  pydantic,
  typing-extensions,
  typing-inspection,

  # tests
  a2wsgi,
  dirty-equals,
  flask,
  gitMinimal,
  inline-snapshot,
  logfire,
  pwdlib,
  pyjwt,
  pytest-xdist,
  pytest-timeout,
  pytestCheckHook,
  python-slugify,
  sentry-sdk,

  # optional-dependencies
  fastapi-cli,
  httpx,
  httpx2,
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
  version = "0.168.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fastapi";
    repo = "fastapi";
    tag = finalAttrs.version;
    hash = "sha256-MjXVx4FIF6ntlIETCQ7ROOUso2oaq0gZ9P969F34zC4=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'timeout = "20"' 'timeout = 20.0'
  '';

  build-system = [ pdm-backend ];

  dependencies = [
    annotated-doc
    anyio
    opentelemetry-api
    starlette
    pydantic
    typing-extensions
    typing-inspection
  ];

  pythonRelaxDeps = [
    "opentelemetry-api"
  ];

  optional-dependencies =
    let
      opentelemetry = [
        opentelemetry-sdk
        opentelemetry-exporter-otlp-proto-http
      ];
      common = [
        fastapi-cli
        httpx
        httpx2
        jinja2
        python-multipart
        email-validator
        uvicorn
        pydantic-settings
        pydantic-extra-types
      ]
      ++ opentelemetry
      ++ uvicorn.optional-dependencies.standard;
    in
    {
      inherit opentelemetry;
      all =
        common
        ++ fastapi-cli.optional-dependencies.standard
        ++ [
          itsdangerous
          pyyaml
        ];
      # FIXME package fastar
      standard = common ++ fastapi-cli.optional-dependencies.standard;
      standard-no-fastapi-cloud-cli =
        common ++ fastapi-cli.optional-dependencies.standard-no-fastapi-cloud-cli;
    };

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    a2wsgi
    dirty-equals
    flask
    gitMinimal
    inline-snapshot
    logfire
    pwdlib
    pyjwt
    pytestCheckHook
    pytest-xdist
    pytest-timeout
    python-slugify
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
