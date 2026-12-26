{ pkgs, ... }:
let
  fail2banWithSsh = {
    services.fail2ban = {
      enable = true;
      bantime-increment.enable = true;

      jails = {
        # A jail whose name and filter do _not_ match
        custom-dropbear.filter = "dropbear";
        # A jail whose filter contains a list value
        custom-list.filter = {
          Definition = {
            failregex = [
              "^.*custom auth failure 1 from <HOST>$"
              "^.*custom auth failure 2 from <HOST>$"
            ];
          };
        };
      };
    };
    services.openssh.enable = true;
  };
in
{
  name = "fail2ban";

  nodes.machine = {
    imports = [ fail2banWithSsh ];
    networking.nftables.enable = true;
  };

  nodes.machineIptables = fail2banWithSsh;

  nodes.client = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.sshpass
      pkgs.netcat
    ];

  };

  testScript = ''
    start_all()

    # Wait for everything to be ready.
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("fail2ban")
    machine.wait_for_unit("sshd")
    machineIptables.wait_for_unit("fail2ban")
    machineIptables.wait_for_unit("sshd")
    client.wait_for_unit("multi-user.target")

    client_addr = "2001:db8:1::1"
    machine_addr = "2001:db8:1::2"
    machine_iptables_addr = "2001:db8:1::3"

    # Verify that querying the version works
    clientVersion = machine.succeed("fail2ban-client -V").rstrip()
    t.assertEqual(clientVersion, "${pkgs.fail2ban.version}")
    serverVersion = machine.succeed("fail2ban-server -V").rstrip()
    t.assertEqual(serverVersion, "${pkgs.fail2ban.version}")

    # Verify that the socket is reachable via the fail2ban group
    machine.succeed("sudo -u nobody -g fail2ban fail2ban-client ping")

    # Verify that fail2ban-client can communicate with the server
    machine.succeed("fail2ban-client ping")

    def assert_ssh_ban_and_unban(server, server_addr):
        # Verify there is not ban and the port is reachable from the client.
        server.succeed(f"test 0 -eq $(fail2ban-client get sshd banned {client_addr})")
        client.succeed(f"nc -w3 -z {server_addr} 22")

        # Cause authentication failure log entries (detach second command since ban may cause timeout).
        client.fail(f"sshpass -p 'wrongpassword' ssh -o StrictHostKeyChecking=no {server_addr}")
        client.execute(f"sshpass -p 'wrongpassword' ssh -o StrictHostKeyChecking=no {server_addr} >&2 &")

        # Verify there is a ban and the port is unreachable from the client.
        server.wait_until_succeeds(f"test 1 -eq $(fail2ban-client get sshd banned {client_addr})")
        client.fail(f"nc -w3 -z {server_addr} 22")

        # Verify that unbanning works
        server.succeed(f"fail2ban-client unban {client_addr}")
        client.succeed(f"nc -w3 -z {server_addr} 22")

    with subtest("nftables ban action"):
        assert_ssh_ban_and_unban(machine, machine_addr)

    with subtest("iptables ban action"):
        assert_ssh_ban_and_unban(machineIptables, machine_iptables_addr)
        machineIptables.succeed("ip6tables -S | grep -q f2b-sshd")

    # Verify that fail2ban-regex works
    regex = r"^matching log entry: <HOST>$"
    line = "matching log entry: 1.2.3.4"
    matches = machine.succeed(f"fail2ban-regex -o matches '{line}' '{regex}'")
    t.assertIn(line, matches)

    # Verify that socket activation works
    machine.succeed("systemctl stop fail2ban.service")
    machine.fail("systemctl --quiet is-active fail2ban.service")
    machine.succeed("fail2ban-client ping")
    machine.succeed("systemctl --quiet is-active fail2ban.service")

    # Verify that jails referencing a filter by string name load properly
    machine.succeed("fail2ban-client status custom-dropbear")
    regexes = machine.succeed("fail2ban-client get custom-dropbear failregex")
    t.assertIn("[0]:", regexes)

    # Verify that filters with list values get serialized correctly
    regexes = machine.succeed("fail2ban-client get custom-list failregex")
    t.assertIn("|- [0]: ^.*custom auth failure 1 from <HOST>$", regexes)
    t.assertIn("`- [1]: ^.*custom auth failure 2 from <HOST>$", regexes)

    # Verify that custom filters are included in fail2ban.service restartTriggers
    triggers_file = machine.succeed(
        "systemctl cat fail2ban.service | sed -n 's/^X-Restart-Triggers=//p'"
    ).strip()
    triggers = machine.succeed(f"cat {triggers_file}")
    custom_filter = machine.succeed("readlink -f /etc/fail2ban/filter.d/custom-list.conf").strip()
    t.assertIn(custom_filter, triggers)
  '';
}
