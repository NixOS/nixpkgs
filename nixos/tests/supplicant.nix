{ lib, ... }:
{
  name = "supplicant";
  meta.maintainers = [ ];

  nodes.machine = {
    specialisation.off.configuration.networking.supplicant = lib.mkForce { };
    networking.supplicant.LAN = {
      driver = "wired";
      extraConf = "ap_scan=0";
    };
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("supplicant-lan@eth1.service")

    # Turning it on again has to reach eth1, which was there the whole time.
    machine.succeed("/run/booted-system/specialisation/off/bin/switch-to-configuration test")
    machine.fail("systemctl is-active supplicant-lan@eth1.service")
    machine.succeed("/run/booted-system/bin/switch-to-configuration test")
    machine.wait_until_succeeds("systemctl is-active supplicant-lan@eth1.service", timeout=60)

    machine.fail("test -e /etc/systemd/system/multi-user.target.wants/supplicant-lan@.service")
  '';
}
