{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.mission-center;
in
{
  options.programs.mission-center = {
    enable = lib.mkEnableOption "Mission Center, with per-process network usage through nethogs";

    package = lib.mkPackageOption pkgs "mission-center" { };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    security.wrappers.nethogs = {
      owner = "root";
      group = "root";
      capabilities = "cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+ep";
      source = lib.getExe pkgs.nethogs;
    };
  };
}
