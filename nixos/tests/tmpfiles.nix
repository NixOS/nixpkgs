{ lib, ... }:
{
  name = "tmpfiles";

  nodes.machine =
    { ... }:
    {
      boot.tmpfiles.systemd.enable = false;
      boot.tmpfiles.seedfiles.enable = true;

      systemd.tmpfiles.rules = [
        "d /var/lib/tmpfiles-test 0755 root root - -"
        "f /var/lib/tmpfiles-test/hello 0644 root root - hello-from-tmpfiles"
      ];
    };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.succeed("systemctl is-active systemd-tmpfiles-setup.service")
    machine.succeed("test -d /var/lib/tmpfiles-test")
    machine.succeed("grep -q hello-from-tmpfiles /var/lib/tmpfiles-test/hello")

    # resetup service is used by switch-to-configuration
    machine.succeed("rm -rf /var/lib/tmpfiles-test")
    machine.succeed("systemctl start systemd-tmpfiles-resetup.service")
    machine.succeed("test -d /var/lib/tmpfiles-test")
    machine.succeed("grep -q hello-from-tmpfiles /var/lib/tmpfiles-test/hello")
  '';
}
