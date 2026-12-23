{ lib, ... }:

let
  # Without escaping, upsd and upsmon both read only "test" as the password,
  # so login succeeds. But upsmon reads the rest of the password as the
  # MONITOR role and runs as a secondary instead of a primary.
  password = ''test"password'';

  monitorSettings = pkgs: {
    POLLFREQ = 1;
    POLLFREQALERT = 1;
    FINALDELAY = 0;
    # Observe shutdown requests without powering off the test machines.
    SHUTDOWNCMD = "${lib.getExe' pkgs.coreutils "touch"} /run/ups-shutdown";
  };

  mkServer = mode: { pkgs, ... }: {
    power.ups = {
      enable = true;
      inherit mode;
      # Exercise the local driver stack without requiring physical USB hardware.
      ups.test = {
        driver = "dummy-ups";
        port = "${pkgs.writeText "ups.dev" ''
          ups.status: OL
          battery.charge: 100
        ''}";
        directives = [ "mode = dummy-once" ];
      };
      users = {
        primary = {
          passwordFile = "${pkgs.writeText "ups-password" password}";
          upsmon = "primary";
          actions = [ "SET" ];
        };
        secondary = {
          passwordFile = "${pkgs.writeText "ups-password" password}";
          upsmon = "secondary";
        };
      };
      upsmon = {
        monitor.test.user = "primary";
        settings = monitorSettings pkgs;
      };
    };
  };
in
{
  name = "ups";
  meta.maintainers = [ lib.maintainers.booxter ];

  nodes = {
    standalone = mkServer "standalone";

    server = {
      imports = [ (mkServer "netserver") ];
      power.ups = {
        openFirewall = true;
        upsd.listen = [ { address = "0.0.0.0"; } ];
      };
    };

    client = { pkgs, ... }: {
      power.ups = {
        enable = true;
        mode = "netclient";
        upsmon = {
          monitor.remote = {
            system = "test@server";
            user = "secondary";
            passwordFile = "${pkgs.writeText "ups-password" password}";
            type = "secondary";
          };
          settings = monitorSettings pkgs;
        };
      };
    };
  };

  testScript = ''
    start_all()

    with subtest("standalone UPS"):
        for unit in ["upsdrv.service", "upsd.service", "upsmon.service"]:
            standalone.wait_for_unit(unit)

        standalone.wait_until_succeeds("upsc test@localhost ups.status | grep -x OL")
        standalone.wait_until_succeeds(
            'test "$(upsc -c test@localhost | wc -l)" -eq 1'
        )
        standalone.succeed("test ! -e /run/ups-shutdown")
        standalone.succeed(
            """upsrw -w -s 'ups.status=OB LB' -u primary -p ${lib.escapeShellArg password} test@localhost"""
        )
        standalone.wait_for_file("/run/ups-shutdown")
        standalone.succeed("upsc test@localhost ups.status | grep -w FSD")

    with subtest("network UPS"):
        for unit in ["upsdrv.service", "upsd.service", "upsmon.service"]:
            server.wait_for_unit(unit)

        client.wait_for_unit("upsmon.service")
        client.wait_for_unit("multi-user.target")
        client.fail("systemctl is-active --quiet upsd.service")
        client.fail("systemctl is-active --quiet upsdrv.service")
        client.wait_until_succeeds("upsc test@server ups.status | grep -x OL")
        server.wait_until_succeeds(
            'test "$(upsc -c test@localhost | wc -l)" -eq 2'
        )
        client.succeed("test ! -e /run/ups-shutdown")
        server.succeed("test ! -e /run/ups-shutdown")
        client.succeed(
            """upsrw -w -s 'ups.status=OB LB' -u primary -p ${lib.escapeShellArg password} test@server"""
        )
        client.wait_for_file("/run/ups-shutdown")
        server.wait_for_file("/run/ups-shutdown")
  '';
}
