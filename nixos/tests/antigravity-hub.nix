{ lib, ... }:
{
  name = "antigravity-hub";

  meta.maintainers = with lib.maintainers; [ seirl ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.antigravity-hub = {
        enable = true;
        extraPackages = [ pkgs.git ];
      };

      environment.systemPackages = [ pkgs.curl ];
    };

  testScript = ''
    machine.wait_for_unit("antigravity-hub.service")
    machine.wait_for_open_port(5387)
    machine.succeed("curl -sf http://127.0.0.1:5387/ | grep -q '\"csrfToken\":\"[^\"]'")
  '';
}
