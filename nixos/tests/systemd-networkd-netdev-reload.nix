{ lib, ... }:
{
  name = "systemd-networkd-netdev-reload";
  # changes the bridge priority from 1024 to 2048 and checks whether the networkd service invocation id changed after the
  # reload. if it is the same as it was before the reload we know no service restart happened.

  meta.maintainers = [ lib.maintainers.xqtc161 ];

  nodes.machine =
    { lib, ... }:
    {
      networking.useNetworkd = true;
      networking.useDHCP = false;

      systemd.network.netdevs."10-br0" = {
        netdevConfig = {
          Name = "br0";
          Kind = "bridge";
        };
        bridgeConfig.Priority = 1024;
      };

      specialisation.netdev-reload.configuration = {
        systemd.network.netdevs."10-br0".bridgeConfig.Priority = lib.mkForce 2048;
      };
    };

  testScript = ''
    machine.wait_for_unit("systemd-networkd.service")
    machine.wait_until_succeeds("test $(cat /sys/class/net/br0/bridge/priority) = 1024")
    invocation_id = machine.succeed("systemctl show --value -p InvocationID systemd-networkd.service").strip()
    assert invocation_id

    machine.succeed("/run/current-system/specialisation/netdev-reload/bin/switch-to-configuration test")

    machine.wait_until_succeeds("test $(cat /sys/class/net/br0/bridge/priority) = 2048")
    assert machine.succeed("systemctl show --value -p InvocationID systemd-networkd.service").strip() == invocation_id
  '';
}
