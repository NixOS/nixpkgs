# Run:
#   nix-build -A nixosTests.modularServiceOpenrc

{ lib, ... }:
{
  name = "modular-service-openrc";

  nodes.machine =
    { pkgs, ... }:
    let
      fooDaemon = pkgs.writeShellScript "foo-daemon" ''
        echo started > /var/lib/foo/state
        trap '${pkgs.coreutils}/bin/echo reloaded > /var/lib/foo/state' HUP
        while true; do ${pkgs.coreutils}/bin/sleep 3600 & wait $! || true; done
      '';
    in
    {
      system.modularServices.systemd.enable = false;
      system.modularServices.openrc.enable = true;

      systemd.tmpfiles.rules = [
        "d /var/lib/foo 0755 root root -"
      ];

      system.services.foo = {
        process = {
          argv = [ fooDaemon ];
          reloadSignal = "HUP";
        };
        openrc.service = {
          description = "Foo service";
          directory = "/var/lib/foo";
        };
      };

      system.services.bar = {
        process.argv = [
          (pkgs.writeShellScript "bar-daemon" ''
            while true; do ${pkgs.coreutils}/bin/sleep 3600 & wait $! || true; done
          '')
        ];
        openrc.service.depend = {
          need = [ "foo" ];
          after = [ "foo" ];
        };
        services.db = {
          process.argv = [
            (pkgs.writeShellScript "bar-db-daemon" ''
              while true; do ${pkgs.coreutils}/bin/sleep 3600 & wait $! || true; done
            '')
          ];
          openrc.service.depend = {
            need = [ "bar" ];
            after = [ "bar" ];
            keyword = [ "-shutdown" ];
          };
        };
      };
    };

  testScript = ''
    start_all()

    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("openrc-modular-services.service")

    # Generated init scripts / runlevel links
    machine.succeed("test -f /etc/init.d/foo")
    machine.succeed("test -e /etc/runlevels/default/foo")
    machine.succeed("test -f /etc/init.d/bar")
    machine.succeed("test -f /etc/init.d/bar-db")
    machine.fail("test -e /etc/systemd/system/foo.service")

    # Dependency/ordering mapping rendered into depend()
    machine.succeed("grep -F 'depend() {' /etc/init.d/bar")
    machine.succeed("grep -F 'need foo' /etc/init.d/bar")
    machine.succeed("grep -F 'after foo' /etc/init.d/bar")
    machine.succeed("grep -F 'need bar' /etc/init.d/bar-db")
    machine.succeed("grep -F 'after bar' /etc/init.d/bar-db")
    machine.succeed("grep -F 'keyword -shutdown' /etc/init.d/bar-db")

    # Limited mapping fields rendered
    machine.succeed("grep -F 'description=' /etc/init.d/foo")
    machine.succeed("grep -F 'Foo service' /etc/init.d/foo")
    machine.succeed("grep -F 'directory=/var/lib/foo' /etc/init.d/foo")

    # Runtime: bridge started services and rc-service can manage them
    machine.succeed("rc-service foo status")
    machine.succeed("rc-service bar status")
    machine.succeed("rc-service bar-db status")

    # Service actually ran
    machine.succeed("test \"$(cat /var/lib/foo/state)\" = started")

    # Reload uses mapped signal/pidfile
    machine.succeed("rc-service foo reload")
    machine.wait_until_succeeds("test \"$(cat /var/lib/foo/state)\" = reloaded")

    # Stop/start round-trip
    machine.succeed("rc-service foo stop")
    machine.fail("rc-service foo status")
    machine.succeed("rc-service foo start")
    machine.succeed("rc-service foo status")
  '';
}
