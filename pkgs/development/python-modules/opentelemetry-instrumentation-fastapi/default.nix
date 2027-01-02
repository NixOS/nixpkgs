{
  buildPythonPackage,
  fastapi,
  hatchling,
  httpx,
  opentelemetry-api,
  opentelemetry-instrumentation,
  opentelemetry-instrumentation-asgi,
  opentelemetry-semantic-conventions,
  opentelemetry-test-utils,
  opentelemetry-util-http,
  pytestCheckHook,
  requests,
}:

buildPythonPackage (finalAttrs: {
  inherit (opentelemetry-instrumentation) version src;
  pname = "opentelemetry-instrumentation-fastapi";
  pyproject = true;

  sourceRoot = "${opentelemetry-instrumentation.src.name}/instrumentation/opentelemetry-instrumentation-fastapi";

  build-system = [ hatchling ];

  dependencies = [
    opentelemetry-api
    opentelemetry-instrumentation
    opentelemetry-instrumentation-asgi
    opentelemetry-semantic-conventions
    opentelemetry-util-http
  ];

  optional-dependencies = {
    instruments = [ fastapi ];
  };

  nativeCheckInputs = [
    httpx
    opentelemetry-test-utils
    pytestCheckHook
    requests
  ]
  ++ finalAttrs.passthru.optional-dependencies.instruments;

  # FastAPI 0.162 emits native OpenTelemetry spans, breaking these span-count assertions.
  disabledTestPaths = [
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIManualInstrumentation::test_sub_app_fastapi_call"
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIManualInstrumentation::test_uninstrument_app"
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIManualInstrumentation::test_uninstrument_app_after_instrument"
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIFallback::test_no_instrumentation"
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIHostHeaderURL::test_sub_app_fastapi_call"
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIHostHeaderURLNewSemconv::test_sub_app_fastapi_call"
    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIHostHeaderURLBothSemconv::test_sub_app_fastapi_call"
  ];

  pythonImportsCheck = [ "opentelemetry.instrumentation.fastapi" ];

  meta = opentelemetry-instrumentation.meta // {
    description = "OpenTelemetry Instrumentation for fastapi";
    homepage = "https://github.com/open-telemetry/opentelemetry-python-contrib/blob/main/instrumentation/opentelemetry-instrumentation-fastapi";
  };
})
