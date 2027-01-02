{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.fail2ban-dashboard;
  settingsFormat = pkgs.formats.toml { };
in

{
  options = {
    services.fail2ban-dashboard = {
      enable = lib.mkEnableOption "fail2ban-dashboard";

      package = lib.mkPackageOption pkgs "fail2ban-dashboard" { };

      authPasswordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to a file containing the password used for HTTP basic
          authentication.

          This is preferred over setting
          `services.fail2ban-dashboard.settings.auth-password` directly,
          since that would leave the password world-readable in the Nix
          store.
        '';
      };

      settings = lib.mkOption {
        default = { };
        description = ''
          Configuration for fail2ban-dashboard, written to a TOML
          configuration file. Refer to the upstream documentation for the
          available options:
          <https://github.com/webishdev/fail2ban-dashboard#configuration-file>.
        '';
        example = {
          address = ":5000";
          metrics = true;
        };
        type = lib.types.submodule {
          freeformType = settingsFormat.type;

          options = {
            address = lib.mkOption {
              type = lib.types.str;
              default = "127.0.0.1:3000";
              example = ":5000";
              description = "Address to serve the dashboard on.";
            };

            auth-user = lib.mkOption {
              type = lib.types.str;
              default = "";
              example = "admin";
              description = ''
                Username for HTTP basic authentication. Leave empty to
                disable basic authentication.
              '';
            };

            metrics = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Whether to expose a Prometheus metrics endpoint.";
            };

            metrics-address = lib.mkOption {
              type = lib.types.str;
              default = "127.0.0.1:9100";
              description = "Address to expose the metrics endpoint on.";
            };
          };
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.services.fail2ban.enable;
        message = ''
          fail2ban-dashboard cannot function without fail2ban.
        '';
      }
    ];

    services.fail2ban-dashboard.settings = {
      socket = lib.mkDefault config.services.fail2ban.daemonSettings.Definition.socket;
      cache-dir = lib.mkDefault "/var/cache/fail2ban-dashboard";
    };

    systemd.services.fail2ban-dashboard = {
      description = "Web dashboard for fail2ban";
      wantedBy = [ "multi-user.target" ];
      after = [ "fail2ban.socket" ];
      requires = [
        "network.target"
        "fail2ban.socket"
      ];

      partOf = lib.optional config.networking.firewall.enable "firewall.service";

      serviceConfig = {
        Restart = "always";
        ExecStart =
          let
            args = lib.cli.toGNUCommandLineShell { } {
              port = cfg.port;
              cache-dir = "/var/cache/fail2ban-dashboard";
              socket = config.services.fail2ban.daemonSettings.Definition.socket;
            };
          in
          "${lib.getExe cfg.package} ${args}";

        ExecStartPre =
          let
            authPasswordPlaceholder = "@AUTH_PASSWORD@";
            configFile = settingsFormat.generate "fail2ban-dashboard-config.toml" (
              if cfg.authPasswordFile != null then
                cfg.settings // { auth-password = authPasswordPlaceholder; }
              else
                cfg.settings
            );
          in
          [
            "${lib.getExe' pkgs.coreutils "install"} -m 0600 '${configFile}' /run/fail2ban-dashboard/config.toml"
          ]
          ++
            lib.optional (cfg.authPasswordFile != null)
              "${lib.getExe pkgs.replace-secret} '${authPasswordPlaceholder}' \${CREDENTIALS_DIRECTORY}/auth-password /run/fail2ban-dashboard/config.toml";

        LoadCredential = lib.optional (
          cfg.authPasswordFile != null
        ) "auth-password:${cfg.authPasswordFile}";

        DynamicUser = true;
        User = "fail2ban-dashboard";
        SupplementaryGroups = [ "fail2ban" ];

        UMask = "0077";
        CacheDirectory = "fail2ban-dashboard";
        CacheDirectoryMode = "0700";
        RuntimeDirectory = "fail2ban-dashboard";
        RuntimeDirectoryMode = "0700";
        WorkingDirectory = "/run/fail2ban-dashboard";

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
        ProtectProc = "noaccess";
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
        SystemCallFilter = [ "@system-service" ];
        SocketBindDeny = "any";
        SocketBindAllow =
          let
            portOf = addr: lib.head (builtins.match "^.*:([0-9]+)$" addr);
          in
          [ "tcp:${portOf cfg.settings.address}" ]
          ++ lib.optional cfg.settings.metrics "tcp:${portOf cfg.settings.metrics-address}";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [
    matthiasbeyer
  ];
}
