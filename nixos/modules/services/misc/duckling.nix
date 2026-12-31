{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.duckling;
in
{
  options = {
    services.duckling = {
      enable = lib.mkEnableOption "duckling";

      package = lib.mkPackageOption pkgs [ "haskellPackages" "duckling" ] { };

      address = lib.mkOption {
        type = lib.types.str;
        default = "0.0.0.0";
        example = "127.0.0.1";
        description = ''
          Address on which duckling will listen.
        '';
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = ''
          Port on which duckling will run.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.duckling = {
      description = "Duckling server service";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        ExecStart = lib.escapeShellArgs [
          (lib.getExe' cfg.package "duckling-example-exe")
          "--address"
          cfg.address
          "--port"
          (toString cfg.port)
          "--no-access-log"
          "--no-error-log"
        ];
        Restart = "on-failure";
        DynamicUser = true;

        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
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
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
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

  meta.maintainers = with lib.maintainers; [ charludo ];
}
