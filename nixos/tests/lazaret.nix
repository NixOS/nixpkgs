{ lib, pkgs, ... }:
{
  name = "lazaret";
  meta.maintainers = with lib.maintainers; [ wvhulle ];

  nodes.machine = {
    services.lazaret.enable = true;
    services.clamav.updater.enable = false;

    systemd.tmpfiles.settings."10-clamav-test-signature"."/var/lib/clamav/test.hdb".L.argument = "${
      pkgs.runCommand
        "test.hdb"
        { }
        ''
          echo CLAMAVTEST > testfile
          ${lib.getExe' pkgs.clamav "sigtool"} --sha256 testfile > $out
        ''
    }";
  };

  testScript = ''
    admin_bus_name = "page.codeberg.wvhulle.Lazaret.ClamavAdmin"
    admin_object_path = "/page/codeberg/wvhulle/Lazaret/ClamavAdmin1"

    machine.wait_for_unit("multi-user.target")
    machine.succeed("lazaret --version")

    with subtest("clamd runs on the configuration merged by Lazaret"):
        machine.wait_for_unit("lazaret-settings-merge.service")
        machine.wait_for_unit("clamav-daemon.service")
        machine.succeed("test -s /run/lazaret/clamd.conf")
        machine.wait_for_unit("lazaret-reduction-expiry.timer")

    with subtest("allowed settings reach the admin service"):
        machine.succeed("grep -x DetectPUA /etc/lazaret/tunable-settings")

    with subtest("the admin service is activated over the system bus"):
        machine.succeed(f"busctl introspect {admin_bus_name} {admin_object_path} | grep ClamavAdmin1")
        machine.wait_for_unit("lazaret-clamav-admin.service")

    with subtest("the alert service is installed for graphical sessions"):
        machine.succeed("test -e /etc/systemd/user/graphical-session.target.wants/lazaret.service")
  '';
}
