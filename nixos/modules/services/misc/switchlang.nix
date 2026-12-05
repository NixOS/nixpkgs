{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.switchlang;
  useSystemUinput = config.hardware.uinput.enable;
  uinputRule = lib.optionalString (!useSystemUinput) ''
    SUBSYSTEM=="misc", KERNEL=="uinput", OWNER:="root", GROUP:="switchlang-input", MODE:="0660", TAG-="uaccess", TAG+="systemd", ENV{SWITCHLANG_PRIVATE}="1", OPTIONS+="static_node=uinput"
  '';
  touchpadExceptionRules = lib.concatMapStrings (name: ''
    ENV{ID_INPUT_TOUCHPAD}=="1", ENV{ID_INPUT_KEYBOARD}!="1", ATTRS{name}=="${name}", TAG+="uaccess", ENV{SWITCHLANG_PRIVATE}="0"
  '') cfg.extraUaccessTouchpadNames;
  rules = pkgs.writeTextDir "lib/udev/rules.d/72-switchlang-private.rules" (
    ''
      ${uinputRule}SUBSYSTEM!="input", GOTO="switchlang_private_end"
      KERNEL!="event*", GOTO="switchlang_private_end"
      ${
        lib.optionalString (cfg.seat == "seat0") ''ENV{ID_SEAT}!="", ''
      }ENV{ID_SEAT}!="${cfg.seat}", GOTO="switchlang_private_end"
      ENV{ID_INPUT_KEYBOARD}=="1", OWNER:="root", GROUP:="switchlang-input", MODE:="0660", TAG-="uaccess", ENV{SWITCHLANG_PRIVATE}="1"
      ENV{ID_INPUT_MOUSE}=="1", OWNER:="root", GROUP:="switchlang-input", MODE:="0640", TAG-="uaccess", ENV{SWITCHLANG_PRIVATE}="1"
      ENV{ID_INPUT_TOUCHPAD}=="1", OWNER:="root", GROUP:="switchlang-input", MODE:="0640", TAG-="uaccess", ENV{SWITCHLANG_PRIVATE}="1"
      ENV{ID_INPUT_TOUCHSCREEN}=="1", OWNER:="root", GROUP:="switchlang-input", MODE:="0640", TAG-="uaccess", ENV{SWITCHLANG_PRIVATE}="1"
      ENV{ID_INPUT_TABLET}=="1", OWNER:="root", GROUP:="switchlang-input", MODE:="0640", TAG-="uaccess", ENV{SWITCHLANG_PRIVATE}="1"
      ${touchpadExceptionRules}LABEL="switchlang_private_end"
    ''
    + lib.optionalString (cfg.extraUdevRules != "") "${lib.removeSuffix "\n" cfg.extraUdevRules}\n"
  );
  socketDir = builtins.dirOf cfg.socketPath;
  socketComponents = lib.splitString "/" cfg.socketPath;
  runtimeDirName = lib.removePrefix "/run/" socketDir;
  validSocketPath =
    builtins.match "/run/[^[:space:]\"'`\\$%]+" cfg.socketPath != null
    && !lib.hasSuffix "/" cfg.socketPath
    && !lib.hasInfix "//" cfg.socketPath
    && !(builtins.elem "." socketComponents)
    && !(builtins.elem ".." socketComponents)
    && lib.hasPrefix "/run/" socketDir
    && runtimeDirName != ""
    && !lib.hasPrefix "/" runtimeDirName;
  validTouchpadName = name: builtins.match "[^\"\\\r\n]+" name != null;
in
{
  options.services.switchlang = {
    enable = lib.mkEnableOption "SwitchLang keyboard layout auto-switcher with isolated input service (currently targets Hyprland sessions)";

    package = lib.mkPackageOption pkgs "switchlang" { };

    user = lib.mkOption {
      type = lib.types.strMatching "[a-z_][a-z0-9_-]*";
      example = "alice";
      description = "Desktop user allowed to connect to the SwitchLang input service.";
    };

    seat = lib.mkOption {
      type = lib.types.strMatching "seat[a-zA-Z0-9_-]+";
      default = "seat0";
      description = "Local systemd-logind seat receiving keyboard correction.";
    };

    autostart = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start the SwitchLang tray application automatically in graphical sessions.";
    };

    keyboardName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = if config.services.keyd.enable then "keyd virtual keyboard" else null;
      defaultText = lib.literalExpression ''if config.services.keyd.enable then "keyd virtual keyboard" else null'';
      example = "keyd virtual keyboard";
      description = "Restrict input capture to a single named evdev keyboard device (useful with remappers like keyd).";
    };

    extraUaccessTouchpadNames = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "ASUE120D:00 04F3:31FB Touchpad" ];
      description = "Touchpad device names that retain uaccess ACLs for user-session gesture tools such as Fusuma.";
    };

    extraUdevRules = lib.mkOption {
      type = lib.types.lines;
      default = "";
      example = ''
        SUBSYSTEM=="misc", KERNEL=="uinput", TAG+="systemd"
      '';
      description = "Additional udev rules appended to 72-switchlang-private.rules.";
    };

    socketPath = lib.mkOption {
      type = lib.types.str;
      default = "/run/switchlang/control.sock";
      description = "Unix domain socket path inside a subdirectory of /run/ for tray-to-service communication.";
    };

    sessionTypes = lib.mkOption {
      type = lib.types.nonEmptyListOf (
        lib.types.enum [
          "wayland"
          "x11"
        ]
      );
      default = [
        "wayland"
      ];
      description = "Active systemd-logind session types allowed to trigger keyboard correction.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.sessionTypes != [ ];
        message = "services.switchlang.sessionTypes must not be empty.";
      }
      {
        assertion = validSocketPath;
        message = "services.switchlang.socketPath must be a normalized file path inside a subdirectory of /run/ (e.g. /run/switchlang/control.sock), without whitespace, quotes, backticks, backslashes, '$', or '%'.";
      }
      {
        assertion = builtins.all validTouchpadName cfg.extraUaccessTouchpadNames;
        message = "services.switchlang.extraUaccessTouchpadNames entries must be non-empty and must not contain quotes, backslashes, or newlines.";
      }
    ];

    environment = {
      systemPackages = [ cfg.package ];
      sessionVariables = {
        SWITCHLANG_AUTOSTART_MANAGED = if cfg.autostart then "1" else "0";
        SWITCHLANG_SERVICE_SOCKET = cfg.socketPath;
      };
    };

    boot.kernelModules = [ "uinput" ];
    services.udev.packages = [ rules ];

    users = {
      groups = {
        switchlang = { };
        switchlang-input = { };
        switchlang-client.members = [ cfg.user ];
      };
      users.switchlang = {
        isSystemUser = true;
        group = "switchlang";
        description = "SwitchLang restricted input service";
        extraGroups = [ "switchlang-input" ] ++ lib.optional useSystemUinput "uinput";
      };
    };

    systemd = {
      services = {
        keyd = lib.mkIf config.services.keyd.enable {
          after = [ "switchlang-device-permissions.service" ];
          wants = [ "switchlang-device-permissions.service" ];
          serviceConfig.SupplementaryGroups = [ "switchlang-input" ];
        };

        switchlang-device-permissions = {
          description = "Apply SwitchLang device permissions and revoke obsolete ACLs";
          after = [ "systemd-udevd.service" ];
          before = [ "switchlang-input.service" ];
          requiredBy = [ "switchlang-input.service" ];
          path = [
            pkgs.systemd
            pkgs.coreutils
            pkgs.acl
            pkgs.gnugrep
          ];
          restartTriggers = [ rules ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ''
            udevadm control --reload
            udevadm trigger --subsystem-match=input --action=change
            ${
              lib.optionalString (
                !useSystemUinput
              ) "udevadm trigger --subsystem-match=misc --sysname-match=uinput --action=change\n"
            }udevadm settle
            for device in /dev/input/event*${lib.optionalString (!useSystemUinput) " /dev/uinput"}; do
              [ -e "$device" ] || continue
              if udevadm info --query=property --name="$device" | grep -q '^SWITCHLANG_PRIVATE=1$'; then
                setfacl --remove-all "$device" || [ ! -e "$device" ]
              fi
            done
          '';
        };

        switchlang-input = {
          description = "SwitchLang restricted input service";
          wantedBy = [ "multi-user.target" ];
          requires = [ "switchlang-device-permissions.service" ];
          after = [
            "switchlang-device-permissions.service"
            "systemd-logind.service"
          ]
          ++ lib.optional config.services.keyd.enable "keyd.service";
          environment = lib.optionalAttrs (cfg.keyboardName != null) {
            SWITCHLANG_LINUX_KEYBOARD_NAME = cfg.keyboardName;
          };
          serviceConfig = {
            User = "switchlang";
            Group = "switchlang-client";
            SupplementaryGroups = [ "switchlang-input" ] ++ lib.optional useSystemUinput "uinput";
            UMask = "0007";
            ExecStart = utils.escapeSystemdExecArgs [
              (lib.getExe' cfg.package "switchlang-input-service")
              "--user"
              cfg.user
              "--seat"
              cfg.seat
              "--socket"
              cfg.socketPath
              "--session-types"
              (lib.concatStringsSep "," cfg.sessionTypes)
            ];
            Restart = "on-failure";
            RestartSec = 2;
            KillMode = "control-group";
            TimeoutStopSec = 5;
            LimitCORE = 0;
            NoNewPrivileges = true;
            CapabilityBoundingSet = "";
            ProtectSystem = "strict";
            ProtectHome = true;
            PrivateTmp = true;
            RestrictAddressFamilies = [ "AF_UNIX" ];
            IPAddressDeny = "any";
            RestrictSUIDSGID = true;
            RestrictNamespaces = true;
            LockPersonality = true;
            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectKernelLogs = true;
            ProtectClock = true;
            ProtectHostname = true;
            ProtectControlGroups = true;
            SystemCallArchitectures = "native";
            DevicePolicy = "closed";
            DeviceAllow = [
              "char-input rw"
              "/dev/uinput rw"
            ];
          }
          // lib.optionalAttrs validSocketPath {
            RuntimeDirectory = runtimeDirName;
            RuntimeDirectoryMode = "0750";
          };
        };
      };

      user.services.switchlang = lib.mkIf cfg.autostart {
        description = "SwitchLang keyboard layout auto-switcher";
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        unitConfig = {
          ConditionUser = cfg.user;
          ConditionEnvironment = "HYPRLAND_INSTANCE_SIGNATURE";
        };
        environment = {
          SWITCHLANG_AUTOSTART_MANAGED = "1";
          SWITCHLANG_SERVICE_SOCKET = cfg.socketPath;
        };
        serviceConfig = {
          ExecStart = lib.getExe cfg.package;
          Restart = "on-failure";
          RestartSec = 3;
        };
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ Bumblebee621 ];
}
