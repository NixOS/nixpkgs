{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.yubikey-manager;
in
{
  options = {
    programs.yubikey-manager = {
      enable = lib.mkEnableOption "yubikey-manager";

      package = lib.mkPackageOption pkgs "yubikey-manager" { };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    services = {
      pcscd.enable = true;

      udev.packages = [ cfg.package ];
    };
  };
}
