{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.dux-calendar;
in
{
  imports = [
    (lib.mkRemovedOptionModule [
      "programs"
      "dux-calendar"
      "quickshell"
      "package"
    ] "Dux Calendar now uses dux-qt-runtime, which is included with the package.")
  ];

  options.programs.dux-calendar = {
    enable = lib.mkEnableOption "Dux Calendar, a standalone calendar application";

    package = lib.mkPackageOption pkgs "dux-calendar" { };

    systemd = {
      enable = lib.mkEnableOption "starting Dux Calendar with the graphical session";

      target = lib.mkOption {
        type = lib.types.str;
        default = "graphical-session.target";
        example = "wayland-session.target";
        description = "The systemd user target that starts Dux Calendar.";
      };

      restartIfChanged = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to restart the Dux Calendar user service when its package or configuration changes.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.packages = lib.mkIf cfg.systemd.enable [ cfg.package ];
    systemd.user.services.dcal = lib.mkIf cfg.systemd.enable {
      wantedBy = [ cfg.systemd.target ];
      restartIfChanged = cfg.systemd.restartIfChanged;
    };
  };

  meta.teams = [ lib.teams.duxlabs ];
}
