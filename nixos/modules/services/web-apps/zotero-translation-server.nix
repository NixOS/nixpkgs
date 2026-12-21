{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.zotero-translation-server;
  settingsFormat = pkgs.formats.json { };
  configFile = settingsFormat.generate "zotero-translation-server-config.json" cfg.settings;
  configDir = pkgs.linkFarm "zotero-translation-server-config" [
    {
      name = "default.json5";
      path = "${cfg.package}/share/zotero-translation-server/config/default.json5";
    }
    {
      name = "custom-environment-variables.json";
      path = "${cfg.package}/share/zotero-translation-server/config/custom-environment-variables.json";
    }
    {
      name = "local.json";
      path = configFile;
    }
  ];
in
{
  options.services.zotero-translation-server = {
    enable = lib.mkEnableOption "Zotero translation server";

    package = lib.mkPackageOption pkgs "zotero-translation-server" { };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether to open the firewall for the port specified in
        {option}`services.zotero-translation-server.settings.port`.
      '';
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType = settingsFormat.type;

        options = {
          host = lib.mkOption {
            type = lib.types.str;
            default = "127.0.0.1";
            example = "0.0.0.0";
            description = "The address the Zotero translation server listens on.";
          };

          port = lib.mkOption {
            type = lib.types.port;
            default = 1969;
            example = 8080;
            description = "The port the Zotero translation server listens on.";
          };
        };
      };
      default = { };
      example = lib.literalExpression ''
        {
          host = "0.0.0.0";
          port = 1969;
          allowedOrigins = [ "https://example.com" ];
          trustProxyHeaders = true;
          userAgent = "my-translation-server/1.0 (me@example.com)";
          translators."CrossrefREST.email" = "me@example.com";
        }
      '';
      description = ''
        Configuration for the Zotero translation server, merged on top of
        upstream defaults using `node-config`.

        See upstream [config/default.json5](https://github.com/zotero/translation-server/blob/master/config/default.json5)
        for available options.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.settings.port ];

    systemd.services.zotero-translation-server = {
      description = "Zotero translation server";
      documentation = [ "https://github.com/zotero/translation-server" ];
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      environment = {
        NODE_ENV = "production";
        NODE_CONFIG_DIR = configDir;
        NODE_EXTRA_CA_CERTS = config.security.pki.caBundle;
      };

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        Restart = "on-failure";

        DynamicUser = true;

        # Hardening
        AmbientCapabilities = "";
        CapabilityBoundingSet = "";
        DevicePolicy = "closed";
        LockPersonality = true;
        # V8 JIT requires writable and executable memory
        MemoryDenyWriteExecute = false;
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
          "@pkey"
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ gs-101 ];
}
