{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.nightjar;
in
{
  options.programs.nightjar = {
    enable = lib.mkEnableOption "Nightjar, a game streaming client for Moonlight-compatible hosts";
    package = lib.mkPackageOption pkgs "nightjar" { };

    usbip.enable = lib.mkOption {
      default = false;

      description = ''
        Whether to install the USB/IP tools of the running kernel and enable
        polkit, so that Nightjar can forward webcams, audio devices and other
        USB devices that the user has no permission to open.

        Nightjar asks for an administrator's password before it forwards such a
        device.
      '';

      example = true;
      type = lib.types.bool;
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      cfg.package
    ]
    ++ lib.optional cfg.usbip.enable config.boot.kernelPackages.usbip;

    security.polkit.enable = lib.mkIf cfg.usbip.enable true;
    services.udev.packages = [ cfg.package ];
  };

  meta.maintainers = with lib.maintainers; [ keenanweaver ];
}
