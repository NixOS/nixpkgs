{ pkgs, ... }:
{
  name = "fail2ban-dashboard";

  nodes.machine = _: {
    services.fail2ban = {
      enable = true;
      bantime-increment.enable = true;
    };

    services.fail2ban-dashboard = {
      enable = true;
      authPasswordFile = pkgs.writeText "auth-password" "hunter2";
      settings = {
        address = "127.0.0.1:5123";
        auth-user = "admin";
        metrics = true;
        metrics-address = "127.0.0.1:9101";
      };
    };

    environment.systemPackages = [ pkgs.curl ];
  };

  testScript = ''
    start_all()

    machine.wait_for_unit("fail2ban.service")
    machine.wait_for_unit("fail2ban-dashboard.service")

    machine.wait_until_succeeds(
        "journalctl -u fail2ban-dashboard --no-pager | grep -q 'fail2ban version found'"
    )
    machine.fail(
        "journalctl -u fail2ban-dashboard --no-pager | grep -q 'Could not connect to fail2ban socket'"
    )

    machine.fail("curl --fail http://localhost:5123")
    machine.succeed("curl --fail -u admin:hunter2 http://localhost:5123")
    machine.succeed("curl --fail http://localhost:9101/metrics")
  '';
}
