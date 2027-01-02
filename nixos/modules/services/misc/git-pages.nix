{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) literalExpression types;

  cfg = config.services.git-pages;
in
{
  options = {
    services.git-pages = {
      enable = lib.mkEnableOption "git-pages static site server";
      package = lib.mkPackageOption pkgs "git-pages" { };

      openFirewall = lib.mkOption {
        type = types.bool;
        default = false;
        example = true;
        description = ''
          Whether to open the firewall for git-pages ports (default TCP/3000, TCP/3001 and TCP/3002).
          Use `networking.firewall.allowedTCPPorts` instead if you changed the git-pages ports in your configuration.
        '';
      };

      user = lib.mkOption {
        type = types.str;
        default = "git-pages";
        example = "git-pages";
        description = ''
          User account under which to run git-pages.
          The user will automatically be created if it doesn't yet exist.
        '';
      };
      group = lib.mkOption {
        type = types.str;
        default = cfg.user;
        defaultText = literalExpression "config.services.git-pages.user";
        example = "git-pages";
        description = ''
          Group under which to run git-pages. Only used when `services.git-pages.user` is set.

          The group will automatically be created if it doesn't yet exist.
        '';
      };

      dataDir = lib.mkOption {
        type = types.path;
        default = "/var/lib/git-pages";
        example = "/var/lib/git-pages";
        description = ''
          Data directory for git-pages.
        '';
      };

      settings = lib.mkOption {
        type = with types; nullOr attrs;
        default = null;
        example = { };
        description = ''
          Settings for git-pages, that will then be converted into a config.toml.
          See https://git-pages.org/running-a-server/ for possible configuration options.
        '';
      };

      environment = lib.mkOption {
        type = types.attrs;
        default = { };
        example = { };
        description = ''
          Settings for git-pages, which will be added as environment variables.
          See https://git-pages.org/running-a-server/ for possible configuration options.
        '';
      };

      expiration = {
        enable = lib.mkEnableOption ''
          Enable support for expiring pages.
          See https://git-pages.org/running-a-server/#expiring-sites
        '';
        schedule = lib.mkOption {
          type = types.str;
          default = "hourly";
          example = "hourly";
          description = ''
            Expiration timer schedule. According to [the git-pages documentation](https://git-pages.org/running-a-server/#expiring-sites),
            this interval must be no more than 12 hours.

            See [systemd.time](https://www.freedesktop.org/software/systemd/man/latest/systemd.time.html#Calendar%20Events)
            for possible options.
          '';
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {

    users = {
      users.${cfg.user} = {
        inherit (cfg) home;
        isSystemUser = true;
        group = cfg.group;
      };
      groups.${cfg.group} = { };
    };

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [
      3000
      3001
      3002
    ];

    environment.systemPackages = [ cfg.package ];

    systemd = {

      services =
        let
          config =
            if cfg.settings != null then (pkgs.formats.toml { }.generate "config.toml" cfg.settings) else null;
          configText = if config != null then "-config ${config}" else "";

        in
        {

          git-pages = {
            description = "git-pages";
            after = [ "network.target" ];
            wantedBy = [ "multi-user.target" ];
            path = [ cfg.package ];
            environment = cfg.environment;

            serviceConfig = {
              ExecStart = "${lib.getExe cfg.package} ${configText}";

              User = cfg.user;
              Group = cfg.group;
              WorkingDirectory = cfg.dataDir;
              ReadWritePaths = [ cfg.dataDir ];

              # Hardening bits
              AmbientCapabilities = "";
              CapabilityBoundingSet = "";
              DevicePolicy = "closed";
              DynamicUser = true;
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
              RestrictAddressFamilies = [
                "AF_INET"
                "AF_INET6"
                "AF_NETLINK"
                "AF_UNIX"
              ];
              RestrictNamespaces = true;
              RestrictRealtime = true;
              RestrictSUIDSGID = true;
              SystemCallFilter = lib.concatStringsSep " " [
                "~" # Blocklist
                "@clock"
                "@cpu-emulation"
                "@debug"
                "@module"
                "@mount"
                "@obsolete"
                "@privileged"
                "@raw-io"
                "@reboot"
                "@resources"
                "@swap"
              ];
              UMask = "0077";
            };
          };

          git-pages-expire-sites = lib.mkIf cfg.expiration.enable {
            description = "git-pages";
            after = [ "network.target" ];
            wantedBy = [ "multi-user.target" ];
            path = [ cfg.package ];
            environment = cfg.environment;

            serviceConfig = {
              ExecStart = "${lib.getExe cfg.package} ${configText} -expire-sites";

              Type = "oneshot";
              User = cfg.user;
              Group = cfg.group;
              WorkingDirectory = cfg.dataDir;
              ReadWritePaths = [ cfg.dataDir ];

              # Hardening bits
              AmbientCapabilities = "";
              CapabilityBoundingSet = "";
              DevicePolicy = "closed";
              DynamicUser = true;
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
              RestrictAddressFamilies = [
                "AF_INET"
                "AF_INET6"
                "AF_NETLINK"
                "AF_UNIX"
              ];
              RestrictNamespaces = true;
              RestrictRealtime = true;
              RestrictSUIDSGID = true;
              SystemCallFilter = lib.concatStringsSep " " [
                "~" # Blocklist
                "@clock"
                "@cpu-emulation"
                "@debug"
                "@module"
                "@mount"
                "@obsolete"
                "@privileged"
                "@raw-io"
                "@reboot"
                "@resources"
                "@swap"
              ];
              UMask = "0077";
            };
          };
        };

      timers.git-pages-expire-sites = lib.mkIf cfg.expiration.enable {
        timerConfig = {
          OnCalendar = cfg.expiration.schedule;
          Persistent = cfg.persistent;
        };
      };
    };
  };

  meta.maintainers = with lib.maintainers; [
    phntxx
  ];
}
