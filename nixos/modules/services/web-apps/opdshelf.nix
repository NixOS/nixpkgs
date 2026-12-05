{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.opdshelf;

  environment = lib.mapAttrs (
    _: value: if lib.isBool value then lib.boolToString value else toString value
  ) cfg.settings;
in

{
  meta.maintainers = with lib.maintainers; [ skilletfun ];

  options.services.opdshelf = {
    enable = lib.mkEnableOption "opdshelf";

    package = lib.mkPackageOption pkgs "opdshelf" { };

    settings = lib.mkOption {
      description = ''
        Configuration of opdshelf.
        See <https://github.com/DanielPereod/opdshelf#configuration> for a list of options.
      '';
      example = {
        HOST = "0.0.0.0";
        PORT = 3000;
      };

      type = lib.types.submodule {
        freeformType =
          with lib.types;
          attrsOf (oneOf [
            str
            int
            bool
          ]);

        options = {
          HOST = lib.mkOption {
            type = lib.types.str;
            description = "The host to listen on.";
            default = "127.0.0.1";
            example = "0.0.0.0";
          };

          PORT = lib.mkOption {
            type = lib.types.port;
            description = "The port to listen on.";
            default = 3000;
          };

          BOOKS_DIR = lib.mkOption {
            type = lib.types.str;
            description = "Library folder.";
            default = "/var/lib/opdshelf";
          };
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.opdshelf = {
      wantedBy = [ "multi-user.target" ];

      inherit environment;

      serviceConfig = {
        User = "opdshelf";
        Group = "opdshelf";
        DynamicUser = true;
        StateDirectory = "opdshelf";
        StateDirectoryMode = "0700";

        ExecStart = lib.getExe cfg.package;

        # hardening
        AmbientCapabilities = "";
        CapabilityBoundingSet = [ "" ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        ReadWritePaths = [ cfg.settings.BOOKS_DIR ];
        RemoveIPC = true;
        RestrictAddressFamilies = [ "AF_INET AF_INET6" ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SocketBindAllow = "tcp:${toString cfg.settings.PORT}";
        SocketBindDeny = "any";
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
    };
  };
}
