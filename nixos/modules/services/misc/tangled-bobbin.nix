{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.tangled-bobbin;

  inherit (lib)
    mkEnableOption
    mkOption
    mkPackageOption
    types
    ;

  settingsFormat = pkgs.formats.toml { };

  rendered = settingsFormat.generate "bobbin.toml" (
    lib.filterAttrs (_: value: value != { }) (
      lib.filterAttrsRecursive (_: value: value != null) cfg.settings
    )
  );

  configFile =
    if pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform then
      pkgs.runCommand "bobbin-config.toml" { nativeBuildInputs = [ cfg.package ]; } ''
        bobbin --config ${rendered} validate
        ln -s ${rendered} $out
      ''
    else
      rendered;
in
{
  options.services.tangled-bobbin = {
    enable = mkEnableOption "bobbin, the Tangled network index";

    package = mkPackageOption pkgs "tangled-bobbin" { };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/bobbin.env";
      description = ''
        Environment file as defined in {manpage}`systemd.exec(5)`.
        Every `BOBBIN_*` variable it sets overrides the matching key in
        {option}`services.tangled-bobbin.settings`, so use it for secrets.
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;

        options = {
          server = {
            binds = mkOption {
              type = types.listOf types.str;
              default = [
                "127.0.0.1:8090"
                "[::1]:8090"
              ];
              description = "Addresses the XRPC server listens on.";
            };

            trusted_proxies = mkOption {
              type = types.listOf types.str;
              default = [ ];
              example = [ "127.0.0.1" ];
              description = ''
                IP addresses or CIDR blocks of reverse proxies in front of bobbin,
                whose `x-forwarded-for` header bobbin trusts.
                Leave empty when bobbin takes connections directly.
              '';
            };

            cors_origins = mkOption {
              type = types.listOf types.str;
              default = [ ];
              example = [ "https://tangled.example.com" ];
              description = "Browser origins allowed to call XRPC, or `*` for every origin.";
            };
          };

          service_auth.did = mkOption {
            type = types.str;
            example = "did:web:index.example.com";
            description = "The index's own DID.";
          };

          hydrant.url = mkOption {
            type = types.str;
            example = "wss://hydrant.example.com";
            description = "Base URL of the hydrant instance bobbin rebuilds its index from on every start.";
          };

          slingshot.url = mkOption {
            type = types.str;
            example = "https://hydrant.example.com";
            description = "Slingshot used to fetch records and resolve identities.";
          };

          mirror.url = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "https://mirror.example.com";
            description = "Knotmirror serving repository contents. Without it, repository pages have no code.";
          };
        };
      };
      default = { };
      description = ''
        Configuration for bobbin. Keys beyond the ones declared here are passed through unchanged,
        and `bobbin validate` checks the result at build time.
        Run `bobbin config-template` for the full list of keys.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.services.tangled-bobbin = {
      description = "Tangled network index";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        DynamicUser = true;
        EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
        ExecStart = "${lib.getExe cfg.package} --config ${configFile}";
        Restart = "on-failure";
        RestartSec = 5;
        LimitNOFILE = 65536;
        CapabilityBoundingSet = [ "" ];
        NoNewPrivileges = true;
        ProtectProc = "invisible";
        ProcSubset = "pid";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        PrivateUsers = true;
        ProtectHostname = true;
        ProtectClock = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
        SystemCallArchitectures = "native";
        UMask = "0077";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ esteve ];
}
