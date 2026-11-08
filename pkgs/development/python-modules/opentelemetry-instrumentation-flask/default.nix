{
  buildPythonPackage,
  flask,
  hatchling,
  opentelemetry-api,
  opentelemetry-instrumentation,
  opentelemetry-instrumentation-wsgi,
  opentelemetry-semantic-conventions,
  opentelemetry-test-utils,
  opentelemetry-util-http,
  packaging,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  inherit (opentelemetry-instrumentation) version src;
  pname = "opentelemetry-instrumentation-flask";
  pyproject = true;

  sourceRoot = "${opentelemetry-instrumentation.src.name}/instrumentation/opentelemetry-instrumentation-flask";

  build-system = [ hatchling ];

  dependencies = [
    opentelemetry-api
    opentelemetry-instrumentation
    opentelemetry-instrumentation-wsgi
    opentelemetry-semantic-conventions
    opentelemetry-util-http
    packaging
  ];

  optional-dependencies = {
    instruments = [ flask ];
  };

  nativeCheckInputs = [
    opentelemetry-test-utils
    pytestCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.instruments;

  pythonImportsCheck = [ "opentelemetry.instrumentation.flask" ];

  meta = opentelemetry-instrumentation.meta // {
    homepage = "https://github.com/open-telemetry/opentelemetry-python-contrib/blob/main/instrumentation/opentelemetry-instrumentation-flask";
    description = "Flask Middleware for OpenTelemetry based on the WSGI middleware";
  };
})
