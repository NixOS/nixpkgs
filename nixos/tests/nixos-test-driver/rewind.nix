# A test in Rewind VM. The VM runs both the test script and the machine.
{ lib, ... }:
{
  name = "rewind";
  meta.maintainers = with lib.maintainers; [ KiaraGrouwstra ];
  # hydra builders lack feature `rewind-<vendor>`
  meta.hydraPlatforms = [ ];

  rewindvms.machine = { };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    # PID 1 is systemd
    machine.succeed("test \"$(readlink /proc/1/exe)\" = \"$(readlink -f /run/current-system/systemd/lib/systemd/systemd)\"")
    machine.fail("systemd-detect-virt --container")
    assert machine.succeed("systemctl is-system-running").strip() == "running"
  '';
}
