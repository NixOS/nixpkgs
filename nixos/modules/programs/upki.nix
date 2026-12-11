{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.upki;
  format = pkgs.formats.toml { };
  configFile = format.generate "upki.toml" cfg.settings;
in
{
  options.services.upki = {
    enable = lib.mkEnableOption "upki certificate infrastructure cache updates";

    package = lib.mkPackageOption pkgs "upki" { };

    interval = lib.mkOption {
      type = lib.types.str;
      default = "2h";
      example = "1h";
      description = "How often to update the upki cache.";
    };

    settings = lib.mkOption {
      inherit (format) type;
      default = { };
      description = "Settings written to the upki config file.";
      example = lib.literalExpression ''
        {
          cache-dir = "/var/cache/upki";
          revocation.fetch-url = "https://upki.rustls.dev/revocation/";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
          intermediates.fetch-url = "https://upki.rustls.dev/intermediates/";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
          intermediates.fetch-url = "https://upki.rustls.dev/intermediates/";
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        }
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    environment.etc."upki/config.toml".source = configFile;

    services.upki.settings = {
      cache-dir = lib.mkDefault "/var/cache/upki";
      revocation.fetch-url = lib.mkDefault "https://upki.rustls.dev/revocation/";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      intermediates.fetch-url = lib.mkDefault "https://upki.rustls.dev/intermediates/";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      intermediates.fetch-url = lib.mkDefault "https://upki.rustls.dev/intermediates/";
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    users.users.upki = {
      isSystemUser = true;
      group = "upki";
    };
    users.groups.upki = { };

    systemd.services.upki-fetch = {
      description = "Update the upki cache";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];

      restartTriggers = [ config.environment.etc."upki/config.toml".source ];

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe cfg.package} --config-file /etc/upki/config.toml fetch";
        User = "upki";
        Group = "upki";
        ConfigurationDirectory = "upki";
<<<<<<< HEAD
<<<<<<< HEAD
        CacheDirectory = "upki/revocation";
=======
<<<<<<< HEAD
        CacheDirectory = "upki/revocation";
=======
        CacheDirectory = "upki";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        CacheDirectory = "upki";
=======
        CacheDirectory = "upki/revocation";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        CacheDirectoryMode = "0755";
        UMask = "0022";

        # Hardening
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectKernelLogs = true;
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
        ];
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        RemoveIPC = true;
        ProcSubset = "pid";
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
        CapabilityBoundingSet = [ "" ];
        AmbientCapabilities = [ "" ];
      };
    };

    systemd.timers.upki-fetch = {
      description = "Update the upki cache every ${cfg.interval}";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "10min";
        OnUnitActiveSec = cfg.interval;
      };
    };
  };

  meta = {
    maintainers = [
      lib.maintainers.skyesoss
      lib.maintainers.cpu
    ];
  };
}
