{ ... }:

{
  name = "lirc";

  nodes.machine = {
    services.lirc = {
      enable = true;
      options = ''
        [lircd]
        driver = udp
        device = 8765
      '';
      configs = [
        ''
          begin remote
            name test
            flags RAW_CODES
            gap 100000
            begin raw_codes
              name KEY_POWER
                9000 4500 560
            end raw_codes
          end remote
        ''
      ];
    };

    systemd.services.lircd.serviceConfig = {
      CapabilityBoundingSet = "";
      SystemCallFilter = [
        "@system-service"
        "~@chown"
      ];
    };
  };

  testScript = ''
    machine.wait_for_unit("lircd.socket")
    machine.fail("systemctl is-active lircd.service")
    socket = "/run/lirc/lircd"
    assert machine.succeed(f"stat -c '%U:%G %a' {socket}").strip() == "lirc:lirc 660"
    socket_inode = machine.succeed(f"stat -c %i {socket}")

    # Query the daemon through the socket to trigger activation.
    query = f'irsend -d {socket} LIST test "" 2>&1'
    assert "KEY_POWER" in machine.succeed(query)
    machine.wait_for_unit("lircd.service")
    for directory in ["/run/lirc", "/run/lirc/lock"]:
        assert machine.succeed(f"stat -c '%U:%G' {directory}").strip() == "lirc:lirc"

    machine.succeed("systemctl restart lircd.service")
    assert machine.succeed(f"stat -c %i {socket}") == socket_inode
    assert "KEY_POWER" in machine.succeed(query)
  '';
}
