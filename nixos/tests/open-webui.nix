{
  config,
  lib,
  pkgs,
  ...
}:
let
  mainPort = "8080";
  webuiName = "NixOS Test";
  otlpEndpoint = "127.0.0.1:4317";
  otelServiceName = "open-webui-nixos-test";
in
{
  name = "open-webui";
  meta = with lib.maintainers; {
    maintainers = [ shivaraj-bh ];
  };

  nodes = {
    machine =
      { ... }:
      {
        services.open-webui = {
          enable = true;
          host = "";
          # Use package with all optional dependencies to ensure they are buildable
          package = pkgs.open-webui.overridePythonAttrs (old: {
            dependencies = old.dependencies ++ pkgs.open-webui.optional-dependencies.all;
          });
          environment = {
            # Requires network connection
            RAG_EMBEDDING_MODEL = "";

            ENABLE_OTEL = "True";
            ENABLE_OTEL_TRACES = "True";
            ENABLE_OTEL_METRICS = "True";
            ENABLE_OTEL_LOGS = "True";
            OTEL_EXPORTER_OTLP_ENDPOINT = "http://${otlpEndpoint}";
            OTEL_EXPORTER_OTLP_INSECURE = "True";
            OTEL_METRICS_EXPORT_INTERVAL_MILLIS = "1000";
            OTEL_SERVICE_NAME = otelServiceName;
          };

          # Test that environment variables can be
          # overridden through a file.
          environmentFile = config.node.pkgs.writeText "test.env" ''
            WEBUI_NAME="${webuiName}"
          '';
        };

        # Prints all the telemetry it receives to the journal.
        services.opentelemetry-collector = {
          enable = true;
          settings = {
            receivers.otlp.protocols.grpc.endpoint = otlpEndpoint;
            exporters.debug.verbosity = "detailed";
            service.pipelines =
              lib.genAttrs
                [
                  "traces"
                  "metrics"
                  "logs"
                ]
                (_: {
                  receivers = [ "otlp" ];
                  exporters = [ "debug" ];
                });
          };
        };
      };
  };

  testScript = ''
    import json
    import xml.etree.ElementTree as xml

    machine.start()

    machine.wait_for_unit("opentelemetry-collector.service")
    machine.wait_for_unit("open-webui.service")
    machine.wait_for_open_port(${mainPort})

    machine.succeed("curl http://127.0.0.1:${mainPort}")

    # Load the Web UI config JSON and parse it.
    webui_config_json = machine.succeed("curl http://127.0.0.1:${mainPort}/api/config")
    webui_config = json.loads(webui_config_json)

    # Check that the name was overridden via the environmentFile option.
    assert webui_config["name"] == "${webuiName} (Open WebUI)"

    webui_opensearch_xml = machine.succeed("curl http://127.0.0.1:${mainPort}/opensearch.xml")
    webui_opensearch = xml.fromstring(webui_opensearch_xml)

    webui_opensearch_url = webui_opensearch.find(
        ".//{http://a9.com/-/spec/opensearch/1.1/}Url"
    )
    assert (
        webui_opensearch_url is not None
    ), f"no url tag found in {webui_opensearch_xml}"
    assert (
        webui_opensearch_url.get("template") == "http://localhost:8080/?q={searchTerms}"
    ), "opensearch url doesn't match the configured port"

    def wait_for_telemetry(pattern: str) -> None:
        machine.wait_until_succeeds(
            f"journalctl -u opentelemetry-collector.service -o cat | grep -E -- '{pattern}'",
            timeout=60,
        )

    with subtest("OpenTelemetry data reaches the collector"):
        wait_for_telemetry(r"service\.name: Str\(${otelServiceName}\)")

    with subtest("OpenTelemetry traces are exported"):
        wait_for_telemetry(r"Name +: GET /api/config")

    with subtest("OpenTelemetry metrics are exported"):
        wait_for_telemetry(r"-> Name: http\.server\.requests")
        wait_for_telemetry(r"-> Name: webui\.users\.total")

    with subtest("OpenTelemetry logs are exported"):
        wait_for_telemetry(r"LogRecord #[0-9]+")
  '';
}
