{
  config,
  options,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.nightscout;
  opt = options.services.nightscout;
in
{
  options.services.nightscout = {
    enable = lib.mkEnableOption "Nightscout (cgm-remote-monitor)";

    package = lib.mkPackageOption pkgs "nightscout" { };

    host = lib.mkOption {
      type = lib.types.nonEmptyStr;
      default = "127.0.0.1";
      description = "Address on which Nightscout listens.";
      example = "0.0.0.0";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 1337;
      description = "Port on which Nightscout listens.";
      example = 1338;
    };

    openFirewall = lib.mkEnableOption "opening ports in the firewall for Nightscout";

    enableLocalDB = lib.mkEnableOption "automatic setup of a local MongoDB database for Nightscout";

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Path to an environment file containing sensitive configuration such as `API_SECRET` and `MONGODB_URI`.

        Values in this file override those specified in {option}`${opt.environment}`.
      '';
      example = "/run/secrets/nightscout.env";
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = ''
        Environment variables used to configure Nightscout.
        See the [upstream documentation](https://github.com/nightscout/cgm-remote-monitor#environment) for available options.

        If `JWT_SECRET_FILE` is unset, a persistent JWT signing key is generated in the service's state directory on first startup.

        Values are stored in the world-readable Nix store. Use {option}`${opt.environmentFile}` for sensitive values.
      '';
      example = lib.literalExpression ''
        {
          INSECURE_USE_HTTP = "true";
          AUTH_DEFAULT_ROLES = "denied";
          ENABLE = "careportal basal dbsize rawbg iob maker cob bwp cage iage sage boluscalc pushover treatmentnotify loop pump profile food openaps bage alexa override cors";
        }
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.nightscout = {
      description = "Nightscout (cgm-remote-monitor)";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ] ++ lib.optional cfg.enableLocalDB "mongodb.service";
      requires = lib.optional cfg.enableLocalDB "mongodb.service";

      environment = {
        NIGHTSCOUT_HOSTNAME = cfg.host;
        PORT = toString cfg.port;
        JWT_SECRET_FILE = "%S/nightscout/jwt-secret";
        MONGODB_URI = lib.mkIf cfg.enableLocalDB "mongodb://127.0.0.1:27017/nightscout";
      }
      // cfg.environment;

      preStart = ''
        # Generate a secret if not given, save it in the state dir.
        if [ ! -e "$JWT_SECRET_FILE" ]; then
          ${lib.getExe pkgs.openssl} rand -hex -out "$JWT_SECRET_FILE" 1024
        fi
      '';

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = cfg.environmentFile;
        Restart = "on-failure";
        RestartSec = "5s";

        DynamicUser = true;
        StateDirectory = "nightscout";
        StateDirectoryMode = "0700";
        UMask = "0077";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = "@system-service";
      };
    };

    services.mongodb.enable = lib.mkIf cfg.enableLocalDB true;

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];
  };

  meta.maintainers = [ lib.maintainers.bddvlpr ];
}
