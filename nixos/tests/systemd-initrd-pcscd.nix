{ lib, hostPkgs, ... }:
{
  name = "systemd-initrd-pcscd";
  meta.maintainers = [ lib.maintainers.jraygauthier ];

  qemu.package = hostPkgs.qemu_test.override { canokeySupport = true; };

  nodes.machine =
    { pkgs, ... }:
    {
      testing.initrdBackdoor = true;
      virtualisation.qemu.options = [
        "-device qemu-xhci,id=usb-bus"
        "-device canokey,bus=usb-bus.0,file=canokey-file"
      ];

      boot.initrd.systemd = {
        pcscd.enable = true;
        # Avoid the extra GApps wrapper, which make-initrd-ng misses.
        extraBin.pcsc_scan = lib.getExe (pkgs.pcsc-tools.override { withGui = false; });
      };
    };

  testScript = ''
    from datetime import timedelta

    machine.wait_for_unit("initrd.target")
    machine.wait_for_unit("pcscd.socket")
    machine.require_unit_state("pcscd.service", "inactive")
    assert machine.succeed("stat -c %a /run/pcscd/pcscd.comm").strip() == "600"

    # This VM reaches local-fs.target before the first client connects.
    # Check the effective ordering even when tmpfiles has already run.
    after = machine.get_unit_property("pcscd.service", "After").split()
    assert "systemd-tmpfiles-setup.service" not in after, after

    with subtest("A PC/SC client activates pcscd and finds the CCID reader"):
        retry(
            lambda _: "canokey" in machine.succeed("pcsc_scan -r").lower(),
            timeout=timedelta(seconds=30),
        )
        machine.require_unit_state("pcscd.service")

    machine.switch_root()
    machine.wait_for_unit("multi-user.target")
  '';
}
