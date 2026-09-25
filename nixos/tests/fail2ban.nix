{ pkgs, ... }:
{
  name = "fail2ban";

  meta.maintainers = pkgs.fail2ban.meta.maintainers;

  nodes.machine = { ... }: {
    services.fail2ban = {
      enable = true;
      bantime-increment.enable = true;

      # a jail whose name and filter do _not_ match
      jails.named-filter.filter = "an existing filter with a different name";
      filters."an existing filter with a different name".Definition.failregex = "example regex: <HOST>";

      # a jail which has a custom filter
      jails.custom-filter = {
        filter.Definition.failregex = "inline filter test: <HOST>";
      };

      # a jail which references a partially overridden action
      jails.action-override = {
        filter = "an existing filter with a different name";
        settings = {
          destemail = "example@localhost";
          mta = "sendmail";
          action_mwl = [
            "%(action_)s"
            "%(mta)s-whois-matches[sender=\"%(sender)s\", dest=\"%(destemail)s\", chain=\"%(chain)s\"]"
          ];
          action = "%(action_mwl)s";
        };
      };

      # a jail referencing a custom action and filter
      jails.test-jail = {
        filter = "example";
        settings.action = "test-action";
      };
      actions.test-action.Definition = {
        actionban = "echo 'Test action ban'";
        actionunban = "echo 'Test action unban'";
      };

      # examples from the options
      actions.sendmail-common.Definition = {
        actionstart = "";
        actionstop = "";
      };
      filters.example = {
        INCLUDES.before = "common.conf";
        Definition = {
          failregex = [
            "^%(__prefix_line)s<HOST>: Login failed:"
            "^%(__prefix_line)s<HOST>: Two-factor challenge failed:"
            "^%(__prefix_line)s<HOST>: Trusted domain error."
          ];
          journalmatch = "_SYSTEMD_UNIT=example.service";
        };
      };
    };
    services.openssh.enable = true;
    networking.nftables.enable = true;
  };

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
    client.wait_for_unit("multi-user.target")

    client_addr = "2001:db8:1::1"
    machine_addr = "2001:db8:1::2"

    @polling_condition
    def fail2ban_running():
      machine.require_unit_state("fail2ban.service", "active")

    def assertFailRegex(jail, *regex):
      output = machine.succeed(f"fail2ban-client get {jail} failregex")
      regex = "^The following regular expression are defined:\n"
      for i in range(0, len(regex) - 1):
        regex += f"|- \\[{i}\\]: {regex[i]}\n"
      regex += f"`- \\[{len(regex) - 1}\\]: {regex[-1]}\n$"
      t.assertRegex(output, regex)

    def assertAction(jail, action, attr, expected):
      output = machine.succeed(
        f"fail2ban-client get {jail} action {action} {attr}"
      ).rstrip()
      t.assertEqual(output, expected)

    def assertRestartTrigger(file, triggers):
      store_file = machine.succeed(f"readlink -f '{file}'").strip()
      t.assertIn(
        store_file,
        triggers,
        msg=f"The store entry referenced by {file} is not part of X-Restart-Triggers"
      )

    with fail2ban_running:
      with subtest("Verify reported versions"):
        clientVersion = machine.succeed("fail2ban-client -V").rstrip()
        t.assertEqual(clientVersion, "${pkgs.fail2ban.version}")
        serverVersion = machine.succeed("fail2ban-server -V").rstrip()
        t.assertEqual(serverVersion, "${pkgs.fail2ban.version}")

      with subtest("Verify that fail2ban-client can communicate with the server"):
        machine.succeed("fail2ban-client ping")
        # Verify that the socket is reachable via the fail2ban group
        machine.succeed("sudo -u nobody -g fail2ban fail2ban-client ping")

      with subtest("Verify the generated configuration"):
        machine.succeed("fail2ban-client --test")
        assertAction("test-jail", "test-action", "actionban", "echo 'Test action ban'")
        assertAction("test-jail", "test-action", "actionunban", "echo 'Test action unban'")
        assertFailRegex(
          "test-jail",
          "[^\n]+: Login failed:",
          "[^\n]+: Two-factor challenge failed:",
          "[^\n]+: Trusted domain error."
        )
        assertFailRegex("named-filter", "example regex: [^\n]+")
        assertFailRegex("custom-filter", "inline filter test: [^\n]+")
        assertAction("action-override", "sendmail-whois-matches", "actionstart", "")
        assertAction("action-override", "sendmail-whois-matches", "actionstop", "")

      with subtest("Verify that custom filters and actions are included in X-Restart-Triggers"):
        triggers_file = machine.succeed(
          "systemctl cat fail2ban.service | sed -n 's/^X-Restart-Triggers=//p'"
        ).strip()
        triggers = machine.succeed(f"cat {triggers_file}").strip().split()
        assertRestartTrigger("/etc/fail2ban/action.d/test-action.local", triggers)
        assertRestartTrigger("/etc/fail2ban/action.d/sendmail-common.local", triggers)
        assertRestartTrigger("/etc/fail2ban/filter.d/an existing filter with a different name.local", triggers)
        assertRestartTrigger("/etc/fail2ban/filter.d/nixos-custom-filter.local", triggers)
        assertRestartTrigger("/etc/fail2ban/filter.d/example.local", triggers)

      with subtest("Verify there is not ban and the port is reachable from the client"):
        machine.succeed(f"test 0 -eq $(fail2ban-client get sshd banned {client_addr})")
        client.succeed(f"nc -w3 -z {machine_addr} 22")

      with subtest("Verify that banning works"):
        # Cause authentication failure log entries (detach second command since ban may cause timeout).
        client.fail(f"sshpass -p 'wrongpassword' ssh -o StrictHostKeyChecking=no {machine_addr}")
        client.execute(f"sshpass -p 'wrongpassword' ssh -o StrictHostKeyChecking=no {machine_addr} >&2 &")
        machine.wait_until_succeeds(f"test 1 -eq $(fail2ban-client get sshd banned {client_addr})")
        client.fail(f"nc -w3 -z {machine_addr} 22")

      with subtest("Verify that unbanning works"):
        machine.succeed(f"fail2ban-client unban {client_addr}")
        client.succeed(f"nc -w3 -z {machine_addr} 22")

      with subtest("Verify that fail2ban-regex works"):
        regex = r"^matching log entry: <HOST>$"
        line = "matching log entry: 1.2.3.4"
        matches = machine.succeed(f"fail2ban-regex -o matches '{line}' '{regex}'")
        t.assertIn(line, matches)

    with subtest("Verify that socket activation works"):
      machine.succeed("systemctl stop fail2ban.service")
      machine.require_unit_state("fail2ban.service", "inactive")
      machine.succeed("fail2ban-client ping")
      machine.require_unit_state("fail2ban.service", "active")
  '';
}
