{ lib, ... }:
{
  name = "rayfish";
  meta.maintainers = with lib.maintainers; [ malix ];

  nodes.machine = {
    services.rayfish = {
      enable = true;
      openFirewall = true;
    };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("rayfish.service")

    with subtest("CLI is installed and runnable"):
      machine.succeed("ray --version")

    with subtest("rayfish system group exists"):
      machine.succeed("getent group rayfish")

    with subtest("daemon stops cleanly with ExecStopPost cleanup"):
      machine.succeed("systemctl stop rayfish.service")
      machine.succeed("test \"$(systemctl is-failed rayfish.service || true)\" != failed")
  '';
}
