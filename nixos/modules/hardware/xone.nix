{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.hardware.xone;
in
{
  options.hardware.xone = {
    enable = lib.mkEnableOption "the xone driver for Xbox One and Xbox Series X|S accessories";

    wired.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to use xone's wired transport (`xone_wired`) for wired Xbox One
        and Xbox Series X|S controllers.

        Disable this if you only use the Xbox Wireless Dongle and want the
        in-tree `xpad` driver to handle wired controllers.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    boot = {
      blacklistedKernelModules = [
        "mt76x2u"
      ]
      ++ lib.optional (!cfg.wired.enable) "xone_wired";
      extraModprobeConfig = lib.mkIf cfg.wired.enable ''
        softdep xpad pre: xone_wired
      '';
      extraModulePackages = with config.boot.kernelPackages; [ xone ];
    };
    hardware.firmware = [ pkgs.xone-dongle-firmware ];
  };

  meta = {
    maintainers = with lib.maintainers; [ rhysmdnz ];
  };
}
