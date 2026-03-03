{ lib, ... }:
{
  name = "jelu";
  meta.maintainers = with lib.maintainers; [ m0streng0 ];

  containers.machine = {
    services.jelu = {
      enable = true;
      openFirewall = true;
    };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("jelu.service")
    machine.wait_for_open_port(11111)

    machine.wait_until_succeeds("curl -fsS http://localhost:11111/ | grep -F '<title>Jelu</title>'")
    machine.succeed("curl -fsS http://localhost:11111/sw.js | grep -F 'workbox'")
    machine.succeed("test -s /var/lib/jelu/database/jelu.db")
  '';
}
