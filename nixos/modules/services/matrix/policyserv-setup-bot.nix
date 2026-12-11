{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkEnableOption
    mkIf
    mkPackageOption
    mkOption
    types
    ;

  cfg = config.services.policyserv-setup-bot;
in

{
  options.services.policyserv-setup-bot = {
    enable = mkEnableOption "policyserv setup bot";

    package = mkPackageOption pkgs "policyserv-setup-bot" { };

    settings = mkOption {
      type = types.submodule {
        freeformType = with types; attrsOf str;
        options = {
          SAFETY_TEAM_ROOM_ID = mkOption {
            type = types.str;
            example = "!room:example.org";
            description = ''
              Room identifier for the management room.

              The room must already exist and have a pending invite for the
              account.
            '';
          };

          STORAGE_PATH = mkOption {
            type = types.str;
            default = "/var/lib/policyserv-setup-bot";
            description = ''
              Path there the bot stores state.
            '';
          };

          POLICYSERV_BASE_URL = mkOption {
            type = types.str;
            example = "https://policyserv.example.org";
            description = ''
              Base URL of your policyserv deployment.
            '';
          };

          POLICYSERV_SERVER_NAME = mkOption {
            type = types.str;
            default = "/var/lib/policyserv-setup-bot";
            description = ''
              Hostname of your policserv deployment.
            '';
          };

          POLICYSERV_EVENT_SIGNING_KEY = mkOption {
            type = types.str;
            description = ''
              Public event key of your policyserv deployment.

              The `policyserv.service` logs the public key on startup.
            '';
          };
        };
      };
      description = ''
        Environment variables that configure policyserv-setup-bot.

        Check the
        [example](https://github.com/matrix-org/policyserv-setup-bot#docker) for
        possible variables.

        Use the {option}`environmentFiles` option to pass secrets.
      '';
    };

    environmentFiles = mkOption {
      type =
        with types;
        listOf (pathWith {
          inStore = false;
        });
      default = [ ];
      example = [ "/run/keys/policyserv-setup-bot.env" ];
      description = ''
        Environment files that can be used to pass secrets.
      '';
    };
  };

  config = mkIf cfg.enable {

    systemd.services.policyserv-setup-bot = {
      wantedBy = [ "multi-user.target" ];
      environment = cfg.settings;
      serviceConfig = {
        DynamicUser = true;
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = cfg.environmentFiles;
        Restart = "on-failure";
        StateDirectory = "policyserv-setup-bot";
        WorkingDirectory = "%S/policyserv-setup-bot";
        UMask = "0077";

        CapabilityBoundingSet = [ "" ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = false; # nodejs jit
        NoNewPrivileges = true;
        PrivateDevices = true;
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
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
      };
    };
  };
}
