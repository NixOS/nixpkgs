{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.services.trek;

  appDir = "/var/lib/trek/app";
in
{
  options.services.trek = {
    enable = lib.mkEnableOption "TREK, a self-hosted collaborative travel planner";

    package = lib.mkPackageOption pkgs "trek" { };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the port TREK listens on in the firewall.";
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType =
          with lib.types;
          attrsOf (
            nullOr (oneOf [
              bool
              int
              str
            ])
          );

        options = {
          PORT = lib.mkOption {
            type = lib.types.port;
            default = 3000;
            description = "Port on which the web interface and API are served.";
          };

          HOST = lib.mkOption {
            type = lib.types.str;
            default = "127.0.0.1";
            example = "0.0.0.0";
            description = "Address TREK binds to.";
          };

          NODE_ENV = lib.mkOption {
            type = lib.types.str;
            default = "production";
            description = ''
              Runtime environment.
              TREK only serves its web interface when this is `production`.
            '';
          };
        };
      };
      default = { };
      example = {
        APP_URL = "https://trek.example.com";
        TRUST_PROXY = 1;
        FORCE_HTTPS = true;
        DEFAULT_LANGUAGE = "en";
      };
      description = ''
        Environment variables for TREK, see the
        [upstream reference](https://github.com/liketrek/TREK/wiki/Environment-Variables).
        Booleans are converted to `"true"` or `"false"`, and `null` values are dropped.

        Do not put secrets here, as they would end up in the world-readable Nix store.
        Use {option}`services.trek.environmentFile` instead.
      '';
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.coercedTo lib.types.path lib.singleton (lib.types.listOf lib.types.path)
      );
      default = null;
      example = "/run/secrets/trek.env";
      description = ''
        Environment files, in the format of {manpage}`systemd.exec(5)`, for variables that must not end up in the Nix store.
        This is where values such as `ENCRYPTION_KEY`, `SMTP_PASS` and `OIDC_CLIENT_SECRET` belong.
      '';
    };

    kitinerary = lib.mkPackageOption pkgs [ "kdePackages" "kitinerary" ] {
      nullable = true;
      extraDescription = "It provides the extractor that imports booking confirmations as reservations. If set to `null`, the booking imports feature is disabled.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.trek = {
      description = "TREK travel planner";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      environment =
        lib.mapAttrs (_: v: if lib.isBool v then lib.boolToString v else toString v) (
          lib.filterAttrs (_: v: v != null) cfg.settings
        )
        // lib.optionalAttrs (cfg.kitinerary != null) {
          KITINERARY_EXTRACTOR_PATH = "${cfg.kitinerary}/libexec/kf6/kitinerary-extractor";
        };

      serviceConfig = {
        Type = "simple";
        DynamicUser = true;

        StateDirectory = [
          "trek"
          "trek/app"
          "trek/data"
          "trek/uploads"
        ];
        StateDirectoryMode = "0700";

        BindReadOnlyPaths = [ "${cfg.package}/share/trek:${appDir}" ];

        WorkingDirectory = "${appDir}/server";
        ExecStart = lib.getExe cfg.package;

        EnvironmentFile = cfg.environmentFile;

        Restart = "on-failure";
        RestartSec = 5;

        AmbientCapabilities = "";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = false; # V8 JITs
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
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
      };
    };

    networking.firewall.allowedTCPPorts = lib.optional cfg.openFirewall cfg.settings.PORT;
  };

  meta.maintainers = with lib.maintainers; [ charludo ];
}
