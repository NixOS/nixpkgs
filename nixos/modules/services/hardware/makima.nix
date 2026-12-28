{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.makima;

  settingsFormat = pkgs.formats.toml { };

  settingValue =
    with lib.types;
    coercedTo (oneOf [
      bool
      int
      float
    ]) (value: if lib.isBool value then lib.boolToString value else toString value) str;

  deviceModule = lib.types.submodule {
    freeformType = settingsFormat.type;

    options = {
      remap = lib.mkOption {
        type = with lib.types; attrsOf (listOf str);
        default = { };
        example = {
          KEY_CAPSLOCK = [ "KEY_ESC" ];
          "KEY_LEFTSHIFT-KEY_UP" = [
            "KEY_LEFTSHIFT"
            "KEY_PAGEUP"
          ];
        };
        description = ''
          Keys or key combinations to remap to other keys or key sequences.
        '';
      };

      commands = lib.mkOption {
        type = with lib.types; attrsOf (listOf str);
        default = { };
        example = {
          "KEY_LEFTMETA-KEY_P" = [ "notify-send makima" ];
        };
        description = ''
          Keys or key combinations to bind to shell commands.  The commands
          run as {option}`services.makima.user` in its systemd user manager.
        '';
      };

      movements = lib.mkOption {
        type = with lib.types; attrsOf str;
        default = { };
        example = {
          "KEY_LEFTSHIFT-KEY_W" = "CURSOR_UP";
        };
        description = ''
          Keys or key combinations to bind to cursor movements or scrolling.
        '';
      };

      settings = lib.mkOption {
        type = lib.types.attrsOf settingValue;
        default = { };
        example = {
          GRAB_DEVICE = true;
          CURSOR_SPEED = 10;
        };
        description = ''
          Settings for the device.  Makima expects every value to be a
          string, so booleans and numbers are converted to strings.
        '';
      };
    };
  };

  configDir = pkgs.linkFarm "makima-config" (
    lib.mapAttrs' (
      name: device:
      lib.nameValuePair "${lib.replaceStrings [ "/" ] [ "" ] name}.toml" (
        settingsFormat.generate (lib.strings.sanitizeDerivationName "${name}.toml") device
      )
    ) cfg.devices
  );
in
{
  options.services.makima = {
    enable = lib.mkEnableOption "makima, a daemon to remap keyboards, mice, controllers and tablets";

    package = lib.mkPackageOption pkgs "makima" { };

    user = lib.mkOption {
      type = lib.types.str;
      example = "alice";
      description = ''
        User to run makima as.  At startup, makima copies the environment of
        this user's systemd user manager, and it exits if that environment
        has neither `XDG_SESSION_TYPE` nor `WAYLAND_DISPLAY`.  The user's
        graphical session therefore has to export its variables to the user
        manager, for example with
        `dbus-update-activation-environment --systemd`, and the service
        restarts every few seconds until it does.  Application-specific
        bindings on Wayland also need `XDG_CURRENT_DESKTOP`.

        On a machine without a graphical session, setting
        `systemd.services.makima.environment.XDG_SESSION_TYPE` to `"tty"`
        lets makima start without one.  makima then keeps that value when
        a graphical session starts later, so application-specific bindings
        stay off.

        The service gets access to input devices and {file}`/dev/uinput`
        through the `input` and `uinput` groups, so the user does not need to
        be a member of them.
      '';
    };

    devices = lib.mkOption {
      type = lib.types.attrsOf deviceModule;
      default = { };
      example = lib.literalExpression ''
        {
          "AT Translated Set 2 keyboard" = {
            remap.KEY_CAPSLOCK = [ "KEY_ESC" ];
            commands."KEY_LEFTMETA-KEY_P" = [ "notify-send makima" ];
          };
          "AT Translated Set 2 keyboard::firefox" = {
            remap.KEY_F1 = [ "KEY_LEFTCTRL" "KEY_T" ];
          };
        }
      '';
      description = ''
        Configuration files for makima, one per device.  The attribute name
        is the name of the device as reported by `evtest`, optionally followed
        by `::<window class>` for application-specific bindings and `::<n>`
        for layout number `n`.  Any `/` in the name is removed, as makima does
        when it matches device names.

        If no devices are set, makima reads its configuration from
        {file}`~/.config/makima` in the home directory of
        {option}`services.makima.user`, and has to be restarted after that
        configuration changes.

        See the [upstream documentation](https://github.com/cyber-sushi/makima#configuration)
        for the available bindings and settings.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.uinput.enable = true;

    systemd.services.makima = {
      description = "Makima remapping daemon";
      documentation = [ "https://github.com/cyber-sushi/makima" ];
      wantedBy = [ "multi-user.target" ];

      # Makima runs `sh -c` before it copies the user manager's PATH
      path = [ pkgs.bash ];

      environment.MAKIMA_CONFIG = lib.mkIf (cfg.devices != { }) "${configDir}";

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        User = cfg.user;
        SupplementaryGroups = [
          config.users.groups.input.name
          config.users.groups.uinput.name
        ];
        Restart = "always";
        RestartSec = 3;

        # Hardening
        CapabilityBoundingSet = "";
        DeviceAllow = [
          "char-input rw"
          "/dev/uinput rw"
        ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        RestrictAddressFamilies = [
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
        UMask = "0077";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ yiyu ];
}
