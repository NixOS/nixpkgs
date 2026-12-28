{ lib, ... }:

{
  name = "musivault";

  nodes = {
    machine =
      { pkgs, ... }:
      {
        services.musivault = {
          enable = true;
          enableLocalDB = true;
          environment = {
            SESSION_SECRET = "test_session_secret";
            JWT_SECRET = "test_jwt_secret";
            DISCOGS_KEY = "test_key";
            DISCOGS_SECRET = "test_secret";
          };
        };
        specialisation.customDataDir.configuration.services.musivault.dataDir = "/srv/musivault";
      };
  };

  testScript =
    { nodes, ... }:
    ''
      def wait_for_musivault():
        machine.wait_for_unit("musivault.service")
        machine.wait_for_open_port(5001)

      with subtest("Musivault listens on localhost only"):
        machine.start()
        wait_for_musivault()
        machine.succeed("ss -tlnH 'sport = :5001' | grep -F '127.0.0.1:5001'")
        machine.fail("ss -tlnH 'sport = :5001' | grep -vF '127.0.0.1:5001'")

      with subtest("Musivault's state moves to a custom data directory"):
        machine.succeed("systemctl stop musivault.service")
        machine.succeed("mv /var/lib/private/musivault /srv/musivault")
        machine.succeed("${nodes.machine.system.build.toplevel}/specialisation/customDataDir/bin/switch-to-configuration test")
        machine.succeed("systemctl start musivault.service")
        wait_for_musivault()
        machine.succeed("findmnt --noheadings --output SOURCE --mountpoint /var/lib/private/musivault | grep -F '[/srv/musivault]'")
        machine.succeed("test -d /srv/musivault/uploads/covers")

      with subtest("Musivault requires its bind mount"):
        machine.succeed("systemctl stop var-lib-private-musivault.mount")
        machine.fail("systemctl is-active musivault.service")
    '';

  meta.maintainers = with lib.maintainers; [ tomhesse ];
}
