{ lib, ... }:
{
  name = "greetd-tuigreet";
  meta.maintainers = with lib.maintainers; [ ilkecan ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings.default_session.command = lib.getExe pkgs.tuigreet;
      };

      # The test instrumentation turns status messages off
      systemd.settings.Manager.ShowStatus = lib.mkForce true;

      # Keeps the boot from finishing until the greeter is on screen
      systemd.services.slow = {
        wantedBy = [ "multi-user.target" ];
        serviceConfig.Type = "oneshot";
        script = ''
          until [[ -e /run/finish-boot ]]; do
            sleep 0.1
          done
        '';
      };
    };

  testScript = ''
    def show_status() -> str:
        return machine.succeed("systemctl show --property ShowStatus --value").strip()

    with subtest("The greeter starts before the boot finishes"):
        machine.wait_until_tty_matches("1", "Username:")
        t.assertEqual(machine.get_unit_property("slow.service", "ActiveState"), "activating")

    with subtest("Boot messages do not cover the greeter"):
        machine.succeed("touch /run/finish-boot")
        machine.wait_for_unit("graphical.target")
        tty = machine.get_tty_text("1")
        t.assertIn("Username:", tty)
        t.assertNotIn("slow.service", tty)
        t.assertNotIn("Reached target", tty)

    with subtest("Boot messages are still logged"):
        machine.succeed("journalctl --boot --grep 'Finished slow.service'")

    with subtest("Status messages are restored when greetd stops"):
        t.assertEqual(show_status(), "no")
        machine.succeed("systemctl stop greetd.service")
        t.assertEqual(show_status(), "yes")
  '';
}
