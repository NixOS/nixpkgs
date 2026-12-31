{
  pkgs,
  config,
  lib,
  ...
}:
let
  cfg = config.services.rktpb;
  uploadDir = "/var/lib/rktpb";
  defaultPort = 6900;
  defaultIp = "127.0.0.1";
  defaultUrl = "http://127.0.0.1:6900";
in
{
  meta.maintainers = with lib.maintainers; [ JackeyDragon ];

  options.services.rktpb = {
    enable = lib.mkEnableOption "the rktpb pastebin service";

    ip = lib.mkOption {
      type = lib.types.str;
      default = defaultIp;
      description = "IP address on which rktpb listens. Defaults to ${defaultIp}.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = defaultPort;
      description = "Port on which rktpb listens. Defaults to ${toString defaultPort}.";
    };

    url = lib.mkOption {
      type = lib.types.str;
      default = defaultUrl;
      description = ''
        Public URL used to generate paste links. Defaults to ${defaultUrl}.
        Changing `services.rktpb.port` does not update this URL automatically.
        Set it to the address and port clients use to reach the service.
      '';
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the configured TCP port in the firewall.";
    };

    package = lib.mkPackageOption pkgs "rktpb" { };
  };

  config = lib.mkIf cfg.enable {
    networking.firewall.allowedTCPPorts = if cfg.openFirewall then [ cfg.port ] else [ ];

    systemd.services.rktpb = {
      description = "rktpb service";
      wantedBy = [ "multi-user.target" ];

      environment = {
        PASTE_ADDRESS = cfg.ip;
        PASTE_PORT = lib.toString cfg.port;
        PASTE_SERVER_URL = cfg.url;
        PASTE_UPLOAD_DIR = uploadDir;

        PASTE_ID_LENGTH = "8";
        PASTE_MAX_AGE = "30 days";
        PASTE_CLI_COLORS = "false";
      };

      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        WorkingDirectory = "${cfg.package}/share/rktpb";

        DynamicUser = true;
        StateDirectory = "rktpb";
        StateDirectoryMode = "0700";
        UMask = "0077";

        Restart = "on-failure";
        RestartSec = "5s";

        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
      };
    };
  };
}
