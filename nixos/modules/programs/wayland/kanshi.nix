{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.kanshi;
in
{
  options.services.kanshi = {
    enable = lib.mkEnableOption ''
      Enable kanshi, a Wayland daemon that automatically configures outputs.
    '';

    package = lib.mkPackageOption pkgs "kanshi" { };

    config = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      description = ''
        Specify a config file to use.
      '';
      default = null;
      example = "/etc/kanshi/config";
    };

    systemd.target = lib.mkOption {
      type = lib.types.str;
      description = ''
        The systemd target that will automatically start the kanshi service.
      '';
      default = "graphical-session.target";
    };
  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.kanshi ];

    systemd.user.services.kanshi = {
      unitConfig = {
        Description = "Dynamic output configuration";
        Documentation = "man:kanshi(1)";
        ConditionEnvironment = "WAYLAND_DISPLAY";
        PartOf = cfg.systemd.target;
        Requires = cfg.systemd.target;
        After = cfg.systemd.target;
      };

      serviceConfig = {
        Type = "simple";
        ExecStart =
          "${lib.getExe cfg.package}"
          + lib.optionalString (cfg.config != null) " --config=${utils.escapeSystemdExecArg cfg.config}";
        Restart = "always";
      };

      wantedBy = [ cfg.systemd.target ];
    };
  };
  meta.maintainers = [ lib.maintainers.macaquinyho ];
}
