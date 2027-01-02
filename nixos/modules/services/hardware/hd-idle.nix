{
  config,
  lib,
  pkgs,
  ...
}:

let

  cfg = config.services.hd-idle;

  globalArgs =
    (lib.optionals (cfg.idleTime != null) [
      "-i"
      (toString cfg.idleTime)
    ])
    ++ (lib.optionals (cfg.commandType != null) [
      "-c"
      cfg.commandType
    ])
    ++ (lib.optionals (cfg.powerCondition != null) [
      "-p"
      (toString cfg.powerCondition)
    ])
    ++ (lib.optionals (cfg.symlinkPolicy != null) [
      "-s"
      (toString cfg.symlinkPolicy)
    ])
    ++ lib.optional cfg.ignoreSpinDownDetection "-I";

  deviceArgs = lib.concatMap (
    name:
    let
      device = cfg.devices.${name};
    in
    [
      "-a"
      name
    ]
    ++ lib.optionals (device.idleTime != null) [
      "-i"
      (toString device.idleTime)
    ]
    ++ lib.optionals (device.commandType != null) [
      "-c"
      device.commandType
    ]
    ++ lib.optionals (device.powerCondition != null) [
      "-p"
      (toString device.powerCondition)
    ]
  ) (lib.attrNames cfg.devices);

  args = globalArgs ++ deviceArgs;

in
{

  options.services.hd-idle = {
    enable = lib.mkEnableOption "hd-idle service";

    idleTime = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.unsigned;
      default = null;
      example = 600;
      description = ''
        Default idle time in seconds for all disks.
        Setting this value to `0` will never spin down the disks.
      '';
    };

    commandType = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "scsi"
          "ata"
        ]
      );
      default = null;
      example = "scsi";
      description = "Default API call to stop the device.";
    };

    powerCondition = lib.mkOption {
      type = lib.types.nullOr (lib.types.ints.between 0 15);
      default = null;
      example = 0;
      description = "Default power condition to send with the issued SCSI START STOP UNIT command.";
    };

    symlinkPolicy = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          0
          1
        ]
      );
      default = null;
      example = 0;
      description = "Policy to resolve symlinks for devices.";
    };

    ignoreSpinDownDetection = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Trigger the spin-down command even if hd-idle considers a disk to be
        spun down already.
      '';
    };

    devices = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { ... }:
          {
            options = {
              idleTime = lib.mkOption {
                type = lib.types.nullOr lib.types.ints.unsigned;
                default = null;
                example = 300;
                description = ''
                  Idle time in seconds for this device.
                '';
              };

              commandType = lib.mkOption {
                type = lib.types.nullOr (
                  lib.types.enum [
                    "scsi"
                    "ata"
                  ]
                );
                default = null;
                example = "ata";
                description = "API call to stop this device.";
              };

              powerCondition = lib.mkOption {
                type = lib.types.nullOr (lib.types.ints.between 0 15);
                default = null;
                example = 2;
                description = "Power condition for this device.";
              };
            };
          }
        )
      );
      default = { };
      example = lib.literalExpression ''
        {
          "sdb" = {
            idleTime = 300;
            commandType = "ata";
          };
          "/dev/disk/by-id/wwn-0x5000c500a3d1d419" = {
            idleTime = 1200;
          };
        }
      '';
      description = "Per-device settings.";
    };

    package = lib.mkPackageOption pkgs "hd-idle" { };
  };

  config = lib.mkIf cfg.enable {

    assertions = [
      {
        assertion = lib.all (name: name != "") (lib.attrNames cfg.devices);
        message = "hd-idle: device attribute names must not be empty";
      }
    ];

    systemd.services.hd-idle = {
      description = "hd-idle disk spin-down daemon";
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} ${lib.escapeShellArgs args}";
        Restart = "on-failure";
        RestartSec = "5s";

        # Hardening
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        UMask = "0077";
        RestrictSUIDSGID = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectClock = true;
        ProtectHostname = true;
        PrivateNetwork = true;
        RestrictAddressFamilies = "none";
        IPAddressDeny = "any";
        ProtectProc = "invisible";
        RestrictNamespaces = true;
        MemoryDenyWriteExecute = true;
        LockPersonality = true;
        RestrictRealtime = true;
        NoNewPrivileges = true;
        SystemCallFilter = [ "@system-service" ];
        SystemCallArchitectures = "native";
        DevicePolicy = "closed";
        DeviceAllow = [ "block-sd rw" ];
        CapabilityBoundingSet = "";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ mx2uller ];
}
