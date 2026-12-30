{ lib, ... }:
{
  name = "freshrss-httpd";
  meta.maintainers = with lib.maintainers; [ abanksss ];

  nodes.machine = {
    services.freshrss = {
      enable = true;
      baseUrl = "http://localhost";
      webserver = "httpd";
      authType = "none";
    };
  };

  testScript = ''
    machine.wait_for_unit("httpd.service")
    machine.wait_for_open_port(80)
    response = machine.succeed("curl --fail-with-body --silent http://localhost/i/")
    assert "<title>FreshRSS</title>" in response, "FreshRSS page didn't load through Apache httpd"
  '';
}
