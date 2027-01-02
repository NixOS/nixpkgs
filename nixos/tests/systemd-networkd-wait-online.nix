{ lib, ... }:
{
  name = "systemd-networkd-wait-online";

  defaults.systemd.targets.network-online.wantedBy = [ "multi-user.target" ];

  nodes = {
    internal = {
      systemd.network = {
        enable = true;
        wait-online.timeout = 30;
        netdevs."10-internal".netdevConfig = {
          Name = "internal0";
          Kind = "dummy";
        };
        networks."10-internal" = {
          matchConfig.Name = "internal0";
          address = [ "10.10.0.1/24" ];
          linkConfig.RequiredForOnline = "no";
        };
      };
    };

    uplink = {
      networking.useNetworkd = true;
      systemd.network.wait-online.timeout = 30;
    };

    runtime = {
      networking.interfaces = lib.mkForce { };
      systemd.network = {
        enable = true;
        wait-online = {
          enable = true;
          timeout = 30;
        };
      };
      systemd.services.write-network = {
        wantedBy = [ "systemd-networkd.service" ];
        before = [ "systemd-networkd.service" ];
        unitConfig.DefaultDependencies = false;
        serviceConfig.Type = "oneshot";
        script = ''
          mkdir -p /run/systemd/network
          cat > /run/systemd/network/10-eth1.network <<EOT
          [Match]
          Name=eth1
          [Network]
          Address=192.168.1.100/24
          EOT
        '';
      };
    };
  };

  testScript = ''
    WAIT_ONLINE = "systemd-networkd-wait-online.service"

    start_all()

    with subtest("wait-online is disabled when networkd has no uplink"):
        internal.wait_for_unit("network-online.target")
        internal.fail(f"systemctl is-active {WAIT_ONLINE}")
        internal.fail(f"systemctl is-failed {WAIT_ONLINE}")

    with subtest("wait-online runs when an uplink is configured"):
        uplink.wait_for_unit("network-online.target")
        uplink.succeed(f"systemctl is-active {WAIT_ONLINE}")

    with subtest("wait-online runs when a network file is written at runtime"):
        runtime.wait_for_unit("network-online.target")
        runtime.succeed(f"systemctl is-active {WAIT_ONLINE}")
  '';
}
