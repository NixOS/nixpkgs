{
  buildPythonPackage,
  googleapis-common-protos,
  hatchling,
  mocket,
  opentelemetry-api,
  opentelemetry-exporter-http-transport,
  opentelemetry-exporter-otlp-common,
  opentelemetry-exporter-otlp-proto-common,
  opentelemetry-proto,
  opentelemetry-sdk,
  opentelemetry-test-utils,
  requests,
  typing-extensions,
  pytestCheckHook,
}:

let
  self = buildPythonPackage {
    inherit (opentelemetry-api) version src;
    pname = "opentelemetry-exporter-otlp-proto-http";
    pyproject = true;

    sourceRoot = "${opentelemetry-api.src.name}/exporter/opentelemetry-exporter-otlp-proto-http";

    build-system = [ hatchling ];

    dependencies = [
      googleapis-common-protos
      opentelemetry-api
      opentelemetry-exporter-http-transport
      opentelemetry-exporter-otlp-common
      opentelemetry-exporter-otlp-proto-common
      opentelemetry-proto
      opentelemetry-sdk
      requests
      typing-extensions
    ]
    ++ opentelemetry-exporter-http-transport.optional-dependencies.requests;

    nativeCheckInputs = [
      mocket
      opentelemetry-test-utils
      pytestCheckHook
    ];

    pythonImportsCheck = [ "opentelemetry.exporter.otlp.proto.http" ];

    doCheck = false;

    # Enable tests via passthru to avoid cyclic dependency with mocket -> fastapi.
    passthru.tests.${self.pname} = self.overridePythonAttrs { doCheck = true; };

    meta = opentelemetry-api.meta // {
      homepage = "https://github.com/open-telemetry/opentelemetry-python/tree/main/exporter/opentelemetry-exporter-otlp-proto-http";
      description = "OpenTelemetry Collector Protobuf over HTTP Exporter";
    };
  };
in
self
