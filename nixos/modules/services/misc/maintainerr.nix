{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.maintainerr;
in
{
  options = {
    services.maintainerr = {
      enable = lib.mkEnableOption "Maintainerr, a rules-based media library maintenance tool for Plex/Jellyfin";

      package = lib.mkPackageOption pkgs "maintainerr" { };

      dataDir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/maintainerr";
        description = ''
          The directory where Maintainerr stores its database, logs, overlays
          and the copy of its web UI that it stages on every start.
        '';
      };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Open ports in the firewall for the Maintainerr web interface.";
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = "maintainerr";
        description = "User account under which Maintainerr runs.";
      };

      group = lib.mkOption {
        type = lib.types.str;
        default = "maintainerr";
        description = "Group under which Maintainerr runs.";
      };

      settings = lib.mkOption {
        type = lib.types.submodule {
          freeformType = lib.types.attrsOf (
            lib.types.oneOf [
              lib.types.str
              lib.types.int
            ]
          );
          options = {
            UI_PORT = lib.mkOption {
              type = lib.types.port;
              default = 6246;
              description = "Port on which the Maintainerr web interface and API listen.";
            };

            UI_HOSTNAME = lib.mkOption {
              type = lib.types.str;
              default = "0.0.0.0";
              example = "127.0.0.1";
              description = "Address on which the Maintainerr web interface and API listen.";
            };

            BASE_PATH = lib.mkOption {
              type = lib.types.str;
              default = "";
              example = "/maintainerr";
              description = ''
                Subpath under which Maintainerr is served, for use behind a
                reverse proxy. Leave empty to serve from the root.
              '';
            };

            TELEMETRY = lib.mkOption {
              type = lib.types.enum [
                "on"
                "off"
              ];
              default = "off";
              description = "Whether Maintainerr sends anonymous usage statistics to its developers.";
            };
          };
        };
        default = { };
        description = ''
          Environment variables used to configure Maintainerr.
          See the upstream source for the full set, such as `LOG_LEVEL`,
          `CORS_ALLOWED_ORIGINS` and `SPORTARR_NET`.

          `DATA_DIR` is set from {option}`services.maintainerr.dataDir`.
          Secrets such as `GITHUB_TOKEN` should be set through
          {option}`services.maintainerr.environmentFiles` instead, as
          values here end up in the world-readable Nix store.
        '';
        example = {
          UI_PORT = 6246;
          BASE_PATH = "/var/lib/maintainerr";
          LOG_LEVEL = "debug";
        };
      };

      environmentFiles = lib.mkOption {
        type = lib.types.listOf lib.types.path;
        default = [ ];
        example = [ "/run/secrets/maintainerr.env" ];
        description = ''
          Environment files passed to the Maintainerr service, for secrets such
          as `GITHUB_TOKEN`. See {manpage}`systemd.exec(5)` for the format.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.settings."10-maintainerr".${cfg.dataDir}.d = {
      inherit (cfg) user group;
      mode = "0700";
    };

    systemd.services.maintainerr = {
      description = "Maintainerr";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      environment = lib.mapAttrs (_: toString) cfg.settings // {
        DATA_DIR = cfg.dataDir;
      };

      serviceConfig = {
        Type = "exec";
        User = cfg.user;
        Group = cfg.group;
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = cfg.environmentFiles;
        SyslogIdentifier = "maintainerr";
        Restart = "on-failure";

        # Hardening
        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateIPC = true;
        PrivateTmp = "disconnected";
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = "strict";
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        ReadWritePaths = [ cfg.dataDir ];
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
      unitConfig.RequiresMountsFor = [ cfg.dataDir ];
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.settings.UI_PORT ];
    };

    users.users = lib.mkIf (cfg.user == "maintainerr") {
      maintainerr = {
        inherit (cfg) group;
        isSystemUser = true;
        home = cfg.dataDir;
      };
    };

    users.groups = lib.mkIf (cfg.group == "maintainerr") {
      maintainerr = { };
    };
  };

  meta.maintainers = with lib.maintainers; [
    allen-liaoo
    kiriwalawren
  ];
}
