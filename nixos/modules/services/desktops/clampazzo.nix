{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.clampazzo;
in
{
  options = {
    services.clampazzo = {
      enable = lib.mkEnableOption "clampazzo, a user daemon that boosts desktop performance by raising the minimum utilization clamp of supported compositors, shells and its currently focused application.";

      package = lib.mkPackageOption pkgs "clampazzo" { };

      uclampMin = lib.mkOption {
        description = "The value of `CLAMPAZZO_UCLAMP_MIN`. Optinal value depends on the CPU.";
        type = lib.types.ints.between 0 1024;
        default = 800;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.packages = [ cfg.package ];

    systemd.user.services.clampazzo = {
      wantedBy = [ "graphical-session.target" ];
      environment.CLAMPAZZO_UCLAMP_MIN = cfg.uclampMin;
    };
  };

  meta.maintainers = pkgs.clampazzo.meta.maintainers;
}
