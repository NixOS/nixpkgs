{
  name = "supplicant";
  meta.maintainers = [ ];

  nodes.machine = {
    networking.supplicant.LAN = {
      driver = "wired";
      extraConf = "ap_scan=0";
    };
    specialisation.named.configuration.networking.supplicant.eth1.driver = "wired";
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("supplicant-lan@eth1.service")
    machine.fail("test -e /etc/systemd/system/multi-user.target.wants/supplicant-lan@.service")

    # eth1 gets its own config, so the LAN instance has to let go of it.
    machine.succeed("/run/booted-system/specialisation/named/bin/switch-to-configuration test")
    machine.wait_for_unit("supplicant-eth1.service")
    machine.fail("systemctl is-active supplicant-lan@eth1.service")
  '';
}
