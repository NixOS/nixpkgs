{ lib, ... }:
{
  name = "nightjar";

  nodes = {
    default = {
      programs.nightjar.enable = true;
    };

    usbip =
      { config, ... }:
      {
        environment.etc."nightjar-usb-helper".source =
          "${config.programs.nightjar.package}/lib/nightjar/nightjar-usb-helper";

        programs.nightjar = {
          enable = true;
          usbip.enable = true;
        };

        virtualisation.qemu.options = [
          "-device qemu-xhci,id=forward"
          "-device usb-mouse,bus=forward.0,id=forwarded,serial=nightjar"
        ];
      };
  };

  testScript = ''
    start_all()

    with subtest("default"):
        default.wait_for_unit("multi-user.target")
        default.succeed("nightjar --version")
        default.succeed("test -e /etc/udev/rules.d/90-nightjar-usb.rules")
        default.fail("command -v usbip")

    usbip.wait_for_unit("multi-user.target")
    helper = usbip.succeed("readlink -f /etc/nightjar-usb-helper").strip()

    with subtest("polkit knows the helper"):
        action = usbip.succeed("pkaction --verbose --action-id io.github.ramazankara.nightjar.usb")
        assert helper in action, action

    device = usbip.wait_until_succeeds("grep -lx nightjar /sys/bus/usb/devices/*/serial")
    busid = device.strip().split("/")[-2]
    sysfs = f"/sys/bus/usb/devices/{busid}"
    vendor = usbip.succeed(f"cat {sysfs}/idVendor").strip()
    product = usbip.succeed(f"cat {sysfs}/idProduct").strip()
    bind = f"pkexec {helper} bind {busid} {vendor}:{product}:nightjar"

    def bound_driver() -> str:
        return usbip.succeed(f"basename $(readlink {sysfs}/driver)").strip()

    with subtest("the device goes to usbip-host and back"):
        assert bound_driver() == "usb"
        usbip.succeed(bind)
        assert bound_driver() == "usbip-host"
        usbip.succeed(f"pkexec {helper} unbind {busid}")
        assert bound_driver() == "usb"

    with subtest("udev releases an unplugged device"):
        usbip.succeed(bind)
        usbip.succeed(f"grep -q {busid} /var/lib/nightjar/usb-bindings")
        usbip.send_monitor_command("device_del forwarded")
        usbip.wait_until_fails(f"test -e {sysfs}")
        usbip.wait_until_fails(f"grep -q {busid} /var/lib/nightjar/usb-bindings", timeout=60)
  '';

  meta.maintainers = with lib.maintainers; [ keenanweaver ];
}
