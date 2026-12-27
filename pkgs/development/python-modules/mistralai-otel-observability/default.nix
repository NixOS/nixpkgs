{
  lib,
  buildPythonPackage,
  fetchPypi,

  # build-system
  hatchling,
  uv-dynamic-versioning,

  # dependencies
  opentelemetry-api,
  opentelemetry-exporter-otlp-proto-http,
  opentelemetry-sdk,
}:

buildPythonPackage (finalAttrs: {
  pname = "mistralai-otel-observability";
  version = "0.6.1";
  pyproject = true;

  src = fetchPypi {
    pname = "mistralai_otel_observability";
    inherit (finalAttrs) version;
    hash = "sha256-Gz5QfgesbSyJOobzRTynq53MZQDVwtaz0WxU8w1kUUA=";
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  # The sdist has no Git metadata for uv-dynamic-versioning
  env.UV_DYNAMIC_VERSIONING_BYPASS = finalAttrs.version;

  # Upstream requires 1.45.1, while nixpkgs currently provides 1.43.0
  pythonRelaxDeps = [ "opentelemetry-api" ];
  dependencies = [
    opentelemetry-api
    opentelemetry-exporter-otlp-proto-http
    opentelemetry-sdk
  ];

  pythonImportsCheck = [ "mistralai.observability.otel" ];

  doCheck = false; # No tests in the sdist

  meta = {
    description = "OTLP-first Mistral AI observability SDK";
    homepage = "https://pypi.org/project/mistralai-otel-observability/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
