{
  config,
  lib,
  pkgs,
  utils,
  ...
}:

let
  inherit (lib) getExe mkOption types;
  inherit (utils) escapeSystemdExecArgs;

  cfg = config.services.prometheus.exporters.ollama;
in
{
  port = 9407;

  extraOpts = {
    ollamaHost = mkOption {
      type = types.str;
      default = "http://localhost:11434";
      description = ''
        URL of the Ollama server the exporter forwards requests to.

        The exporter is a proxy: clients have to send their requests to the exporter
        instead of Ollama, otherwise their requests are not visible in the metrics.
      '';
    };

    requestTimeout = mkOption {
      type = types.ints.unsigned;
      default = 1800;
      description = ''
        Total deadline in seconds for one inference request. `0` disables the deadline.
      '';
    };
  };

  serviceOpts = {
    serviceConfig = {
      ExecStart = escapeSystemdExecArgs (
        [
          (getExe pkgs.ollama-exporter)
          "--host"
          cfg.listenAddress
          "--port"
          (toString cfg.port)
          "--ollama-host"
          cfg.ollamaHost
          "--request-timeout"
          (toString cfg.requestTimeout)
        ]
        ++ cfg.extraFlags
      );
    };
  };
}
