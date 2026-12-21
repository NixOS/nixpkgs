{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.programs.openterface;
in
{
  options.programs.openterface = {
    enable = lib.mkEnableOption ''
      Openterface Mini-KVM companion app.
      Users need 'dialout', 'uucp' and 'video' group membership for serial port and video access.
    '';

    package = lib.mkPackageOption pkgs "openterface-qt" { };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    services.udev.packages = [ cfg.package ];
  };
}
