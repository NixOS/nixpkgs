{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.prometheus.exporters.dnssec;

  checkConfig =
    pkgs.runCommand "checked-dnssec-exporter.conf"
      {
        preferLocalBuild = true;
        inherit configFile;
      }
      ''
        ${lib.getExe cfg.package} -check -config $configFile
        cat <$configFile >$out
      '';

  configFormat = pkgs.formats.toml { };
  configFile = configFormat.generate "dnssec-checks.toml" cfg.configuration;
in
{
  port = 9204;
  extraOpts = {
    package = lib.mkPackageOption pkgs "prometheus-dnssec-exporter" { };

    configuration = lib.mkOption {
      type = lib.types.nullOr lib.types.attrs;
      default = null;
      description = ''
        dnssec exporter configuration as nix attribute set.

        See <https://github.com/chrj/prometheus-dnssec-exporter/blob/master/README.md>
        for the description of the configuration file format.
      '';
      example = lib.literalExpression ''
        {
          records = [
            {
              zone = "ietf.org";
              record = "@";
              type = "SOA";
            }
            {
              zone = "verisigninc.com";
              record = "@";
              type = "SOA";
            }
          ];
        }
      '';
    };

    resolvers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = ''
        DNSSEC capable resolver to be used for the check.
      '';
      example = [
        "0.0.0.0:53"
        "8.8.8.8"
      ];
    };

    timeout = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        DNS request timeout duration.
      '';
      example = "10s";
    };

    enableConfigCheck = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to run a correctness check for the configuration file. This depends
        on the configuration file residing in the nix-store.
      '';
    };
  };

  serviceOpts = {
    serviceConfig =
      let
        checkedConfig = if cfg.enableConfigCheck then toString checkConfig else configFile;
        startScript = pkgs.writeShellScriptBin "prometheus-dnssec-exporter-start" "${lib.concatStringsSep
          " "
          (
            [ "${lib.getExe cfg.package}" ]
            ++ lib.optionals (cfg.configuration != null) [ "-config ${checkedConfig}" ]
            ++ lib.optionals (cfg.listenAddress != null) [
              "-listen-address ${lib.escapeShellArg cfg.listenAddress}:${toString cfg.port}"
            ]
            ++ lib.optionals (cfg.resolvers != [ ]) [
              "-resolvers ${lib.escapeShellArg (lib.concatStringsSep "," cfg.resolvers)}"
            ]
            ++ lib.optionals (cfg.timeout != null) [ "-timeout ${lib.escapeShellArg cfg.timeout}" ]
            ++ cfg.extraFlags
          )
        }";
      in
      {
        ExecStart = lib.getExe startScript;
      };
  };
}
