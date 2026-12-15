{
  config,
  lib,
  name,
  ...
}:
let
  cfg = config.git-pages;
  configFile = "git-pages.toml";
  configOutPath = config.configData.${configFile}.path;
in
{
  _class = "service";
  imports = [ ./default.nix ];
  meta.maintainers = with lib.maintainers; [
    dtomvan
    phanirithvij
  ];
  config = {
    systemd.service = {
      description = "Forge-agnostic static site server";
      documentation = [ "https://git-pages.org/running-a-server/" ];

      after = [ "network.target" ];
      wants = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      restartTriggers = [ config.configData."${configFile}".source ];

      serviceConfig = {
        Restart = "always";

        StateDirectory = name;
        WorkingDirectory = "%S/${name}";
        BindReadOnlyPaths = [ configOutPath ];

        LoadCredential = lib.optional (cfg.secretFile != null) "secrets.toml:${cfg.secretFile}";

        User = name;
        DynamicUser = true;

        # systemd service hardening
        ProtectHome = true;
        MemoryDenyWriteExecute = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectControlGroups = true;
        RestrictSUIDSGID = true;
        RestrictRealtime = true;
        RestrictAddressFamilies = "AF_INET AF_INET6 AF_UNIX";
        RestrictNamespaces = true;
        LockPersonality = true;
        ProtectKernelLogs = true;
        ProtectKernelTunables = true;
        ProtectHostname = true;
        ProtectKernelModules = true;
        PrivateUsers = true;
        ProtectClock = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = "@system-service";
      };
    };
  };
}
