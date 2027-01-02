{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.spice-vdagentd;
in
{
  options = {
    services.spice-vdagentd = {
      enable = lib.mkEnableOption "Spice guest vdagent daemon";
      package = lib.mkPackageOption pkgs "spice-vdagent" { };
    };
  };

  config = lib.mkIf cfg.enable {

    environment.systemPackages = [ cfg.package ];

    systemd.services.spice-vdagentd = {
      description = "spice-vdagent daemon";
      wantedBy = [ "graphical.target" ];
      serviceConfig = {
        Type = "forking";
        ExecStart = "${cfg.package}/bin/spice-vdagentd";
        RuntimeDirectory = "spice-vdagentd";
      };
    };

    systemd.user.services.spice-vdagent = {
      description = "Spice guest session agent";
      documentation = [ "man:spice-vdagent(1)" ];
      unitConfig.ConditionPathExists = "/run/spice-vdagentd/spice-vdagent-sock";
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} -x";
        StandardError = "null";
      };
    };
  };
}
