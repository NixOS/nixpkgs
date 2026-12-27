{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.hardware.i2c;
in

{
  options.hardware.i2c = {
    enable = lib.mkEnableOption ''
      i2c devices support. By default access is granted to users in the "i2c"
      group (will be created if non-existent) and any user with a seat, meaning
      logged on the computer locally
    '';

    group = lib.mkOption {
      type = lib.types.str;
      default = "i2c";
      description = ''
        Grant access to i2c devices (/dev/i2c-*) to users in this group.
        This only applies to [](#opt-hardware.i2c.enable).
      '';
    };

    displays.enable = lib.mkEnableOption ''
      access to the i2c buses of PCI graphics cards, for example to control the
      brightness of external monitors. Access is granted to any user with a
      seat, meaning logged on the computer locally.

      This does not require [](#opt-hardware.i2c.enable), which grants access to
      every bus'';
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.enable || cfg.displays.enable) {
      boot.kernelModules = [ "i2c-dev" ];
    })

    (lib.mkIf cfg.enable {
      users.groups = lib.mkIf (cfg.group == "i2c") {
        i2c = { };
      };

      services.udev.packages = lib.singleton (
        pkgs.writeTextFile {
          name = "i2c-udev-rules";
          text = ''
            # allow group ${cfg.group} and users with a seat use of i2c devices
            ACTION!="remove", KERNEL=="i2c-[0-9]*", TAG+="uaccess", GROUP="${cfg.group}", MODE="660"
          '';
          destination = "/etc/udev/rules.d/70-i2c.rules";
        }
      );
    })

    (lib.mkIf cfg.displays.enable {
      # ddcutil's udev rule gives locally logged-in users access to the i2c buses
      # of PCI graphics cards without requiring membership in `cfg.group`.
      services.udev.packages = [ pkgs.ddcutil ];
    })
  ];

  meta.maintainers = [ lib.maintainers.rnhmjoj ];

}
