{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hardware.fiio-k7;

  inherit (lib.options) mkEnableOption;
  inherit (lib.modules) mkIf;
in {
  options.hardware.fiio-k7.enable = mkEnableOption "support for the fiio-k7 dac";
  config = mkIf cfg.enable {
    services.udev.packages = [pkgs.fiio-k7-udev-rules];
    boot = {
      initrd.services.udev.packages = [pkgs.fiio-k7-udev-rules];
      kernelParams = ["usbcore.quirks=2972:0047:bg"];
      kernelModules = ["snd_usb_audio"];
    };
  };
}
