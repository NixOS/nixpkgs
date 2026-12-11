{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.solaar;
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    maintainers
    mkPackageOption
    ;
in
{
  options.programs.solaar = {
    enable = mkEnableOption "Solaar, the open source driver for Logitech devices.";

    package = mkPackageOption pkgs "solaar" { };

    userService = {
      enable = mkEnableOption "Enable the solaar systemd service for each user.";

      window = mkOption {
        type = types.enum [
          "show"
          "hide"
          "only"
        ];
        default = "hide";
        description = ''
          Start with window showing / hidden / only (no tray icon).
        '';
      };

      batteryIcons = mkOption {
        type = types.enum [
          "regular"
          "symbolic"
          "solaar"
        ];
        default = "regular";
        description = ''
          Prefer regular battery / symbolic battery / solaar icons.
        '';
      };

      extraArgs = mkOption {
        type = types.listOf types.str;
        default = [ ];
        example = [ "--restart-on-wake-up" ];
        description = ''
          Extra arguments to pass to Solaar.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    hardware.logitech.wireless.enable = lib.mkDefault true;
    environment.systemPackages = [ cfg.package ];

    systemd.user.services.solaar = mkIf cfg.userService.enable {
      description = "Solaar, the open source driver for Logitech devices";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
<<<<<<< HEAD
<<<<<<< HEAD
      after = [ "dbus.service" ];
=======
<<<<<<< HEAD
      after = [ "dbus.service" ];
=======
      after = [ "graphical-session.target" ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      after = [ "graphical-session.target" ];
=======
      after = [ "dbus.service" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      serviceConfig = {
        Type = "simple";
        ExecStart = lib.escapeShellArgs (
          [
            (lib.getExe cfg.package)
            "--window"
            cfg.userService.window
            "--battery-icons"
            cfg.userService.batteryIcons
          ]
          ++ cfg.userService.extraArgs
        );
        Restart = "on-failure";
        RestartSec = "5";
      };
    };
  };

  meta = {
    maintainers = [ maintainers.Svenum ];
  };
}
