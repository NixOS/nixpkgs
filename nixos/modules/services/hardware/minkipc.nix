{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe'
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    types
    ;

  cfg = config.services.minkipc;
in
{
  meta.maintainers = [ lib.maintainers.dmfrpro ];

  options.services.minkipc = {
    enable = mkEnableOption "MinkIPC userspace support for Qualcomm QTEE";

    package = mkPackageOption pkgs "minkipc" { };

    clientPackage = mkPackageOption pkgs "qcomtee" {
      extraDescription = "Installed alongside MinkIPC to provide QTEE client libraries and diagnostics.";
    };

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Additional client or diagnostic packages to install.";
    };

    trustedApplicationPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = ''
        Packages providing trusted applications below `lib/qtee-tas`, grouped
        into directories matching device-tree compatible strings.
      '';
    };
  };

  config = mkIf cfg.enable {
    boot.kernelModules = [ "qcomtee" ];

    users.groups.qcomtee = { };

    environment = {
      systemPackages = [
        cfg.package
        cfg.clientPackage
      ]
      ++ cfg.extraPackages
      ++ cfg.trustedApplicationPackages;
      pathsToLink = lib.optional (cfg.trustedApplicationPackages != [ ]) "/lib/qtee-tas";
    };

    services.udev.packages = [ cfg.package ];

    systemd.services = {
      sfsconfig = {
        description = "QTEE secure filesystem configuration";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${cfg.package}/libexec/sfs_config";
        };
      };

      qteesupplicant = {
        description = "Qualcomm QTEE userspace supplicant";
        wantedBy = [ "multi-user.target" ];
        bindsTo = [ "dev-tee0.device" ];
        after = [
          "dev-tee0.device"
          "sfsconfig.service"
        ];
        serviceConfig = {
          Type = "exec";
          User = "root";
          Group = "qcomtee";
          ExecStart = getExe' cfg.package "qtee_supplicant";
          Restart = "always";
          AmbientCapabilities = "CAP_SYS_RAWIO";
          CapabilityBoundingSet = "CAP_SYS_RAWIO";
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ReadWritePaths = [
            "/var/lib/tee"
            "/var/lib/qtee_supplicant"
          ];
        };
      };
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/tee 0755 root root -"
      "d /var/lib/tee/qtee_supplicant 0755 root qcomtee -"
      "d /var/lib/qtee_supplicant 0755 root root -"
      "d /var/lib/qtee_supplicant/vendor 0755 root root -"
      "d /var/lib/qtee_supplicant/vendor/tzstorage 0755 root qcomtee -"
    ];
  };
}
