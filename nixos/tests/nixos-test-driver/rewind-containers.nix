# a rewindvm test with a container: containers run in the VM, and connect over VLAN 1
{ lib, ... }:
{
  name = "rewind-containers";
  meta.maintainers = with lib.maintainers; [ KiaraGrouwstra ];
  meta.hydraPlatforms = [ ];

  rewindvms.machine = { };
  containers.c = { };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    c.start()
    c.wait_for_unit("multi-user.target")
    machine.wait_for_unit("network.target")
    machine.succeed("ip -4 addr show eth1 | grep -q 192.168.1.2/24")
    machine.succeed("ping -c1 -W5 c")
    c.succeed("ping -c1 -W5 machine")
  '';
}
