{
  buildPythonPackage,
  pytestCheckHook,
  hatchling,
  opentelemetry-api,
  opentelemetry-instrumentation,
  opentelemetry-instrumentation-dbapi,
  opentelemetry-test-utils,
  psycopg2,
}:

buildPythonPackage (finalAttrs: {
  inherit (opentelemetry-instrumentation) version src;
  pname = "opentelemetry-instrumentation-psycopg2";
  pyproject = true;

  sourceRoot = "${opentelemetry-instrumentation.src.name}/instrumentation/opentelemetry-instrumentation-psycopg2";

  build-system = [ hatchling ];

  dependencies = [
    opentelemetry-api
    opentelemetry-instrumentation
    opentelemetry-instrumentation-dbapi
  ];

  optional-dependencies = {
    instruments = [ ];
    instruments-any = [ psycopg2 ];
  };

  nativeCheckInputs = [
    opentelemetry-test-utils
    pytestCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.instruments-any;

  pythonImportsCheck = [ "opentelemetry.instrumentation.psycopg2" ];

  meta = opentelemetry-instrumentation.meta // {
    homepage = "https://github.com/open-telemetry/opentelemetry-python-contrib/tree/main/instrumentation/opentelemetry-instrumentation-psycopg2";
    description = "OpenTelemetry Psycopg Instrumentation";
  };
})
