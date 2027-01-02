{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.unsynapsed;

  # Makes udev rules for a given device so the HID interface of it gets `uaccess`.
  # 1. Tag HID (03) Interface with ".UNSYNAPSED_<VENDOR>_<PRODUCT>_<INTERFACE>"
  # 2. Give `uaccess` to the tagged device + interface
  mkDeviceRule =
    device:
    let
      vendorId = lib.toLower device.vendorId;
      productId = lib.toLower device.productId;
      interface = lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString device.interface));
      marker = ".UNSYNAPSED_${lib.toUpper vendorId}_${lib.toUpper productId}_${interface}";
    in
    ''
      ${lib.concatStringsSep ", " [
        ''ACTION=="add|change"''
        ''SUBSYSTEM=="hidraw"''
        ''SUBSYSTEMS=="usb"''
        ''ATTRS{bInterfaceClass}=="03"''
        ''ATTRS{bInterfaceNumber}=="${interface}"''
        ''ENV{${marker}}="1"''
      ]}
      ${lib.concatStringsSep ", " [
        ''SUBSYSTEM=="hidraw"''
        ''ENV{${marker}}="1"''
        ''ATTRS{idVendor}=="${vendorId}"''
        ''ATTRS{idProduct}=="${productId}"''
        ''TAG+="uaccess"''
      ]}
    '';

  udevRules = pkgs.writeTextFile {
    name = "unsynapsed-udev-rules";
    destination = "/etc/udev/rules.d/70-unsynapsed.rules";
    text = lib.concatMapStrings mkDeviceRule cfg.devices;
  };
in
{
  options.programs.unsynapsed = {
    enable = lib.mkEnableOption "UnSynapsed";

    package = lib.mkPackageOption pkgs "unsynapsed" { };

    devices = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {

            vendorId = lib.mkOption {
              type = lib.types.strMatching "[0-9a-fA-F]{4}";
              default = "1532";
              description = ''
                Four-digit hexadecimal USB vendor ID. It's the first part
                of the connection Id (`1532` in `1532:00b4`).

                Defaults to Razer's USB Vendor ID (`1532`).

                UnSynapsed reports this ID when it cannot open a device.
                `UnSynapsed --catalog` lists known connection IDs, and
                Settings > Devices > Linux device permissions shows the
                product and interface for the selected device.
              '';
            };

            productId = lib.mkOption {
              type = lib.types.strMatching "[0-9a-fA-F]{4}";
              example = "00b4";
              description = ''
                Four-digit hexadecimal USB product ID: the part after the
                vendor ID in the connection ID (for example, `00b4` in
                `1532:00b4`).

                UnSynapsed reports this ID when it cannot open a device.
                `UnSynapsed --catalog` lists known connection IDs, and
                Settings > Devices > Linux device permissions shows the
                product and interface for the selected device.
              '';
            };

            interface = lib.mkOption {
              type = lib.types.ints.between 0 255;
              default = 0;
              example = 0;
              description = ''
                USB interface number of the device's HID control interface.

                UnSynapsed reports this number when it is denied access to
                the device and shows it under Settings > Devices > Linux
                device permissions.
              '';
            };
          };
        }
      );
      default = [ ];
      example = lib.literalExpression ''
        [
          {
            productId = "00b4";
            interface = 0;
          }
        ]
      '';
      description = ''
        Additional devices to grant the active desktop user access to. The
        generated udev rules match only the specified USB product and HID
        interface. The optional rules bundled with UnSynapsed are installed
        separately.

        The product ID and interface number are reported when UnSynapsed
        cannot open a device and are shown under Settings > Devices > Linux
        device permissions.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    # NOTE: `services.udev.extraRules` would land in 99-*.rules, but our rules
    # need to precede 73-seat-late.rules which process TAG+="uaccess" for users
    # on the active local seat.
    services.udev.packages = [ cfg.package ] ++ lib.optional (cfg.devices != [ ]) udevRules;
  };

  meta.maintainers = pkgs.unsynapsed.meta.maintainers;
}
