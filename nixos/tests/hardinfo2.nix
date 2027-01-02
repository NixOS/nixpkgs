{ lib, ... }:
{
  name = "hardinfo2";
  meta.maintainers = with lib.maintainers; [
    sigmanificient
    jk
  ];

  nodes.machine =
    { pkgs, ... }:
    {
      systemd.packages = [ pkgs.hardinfo2 ];
    };

  testScript = ''
    machine.succeed("systemctl start hardinfo2.service")
    machine.wait_until_succeeds("systemctl show -p SubState hardinfo2.service | grep exited")

    machine.succeed("grep System /run/hardinfo2/systype")
    # QEMU makes up its DIMMs, but it does fill in the DMI table for them.
    machine.succeed("grep 'Memory Device' /run/hardinfo2/dmi_memory")
    machine.fail("journalctl -u hardinfo2.service | grep 'not found'")
  '';
}
