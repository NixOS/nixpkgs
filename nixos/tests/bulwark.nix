{ pkgs, ... }:
let
  forwardedPort = 3000;
  internalPort = 3000;
in
{
  name = "bulwark";
  meta = with pkgs.lib.maintainers; {
    maintainers = [
      Cameo007
    ];
  };

  nodes.machine = {
    virtualisation.forwardPorts = [
      {
        host.port = forwardedPort;
        guest.port = internalPort;
      }
    ];
    networking.firewall.allowedTCPPorts = [ internalPort ];

    services.bulwark = {
      enable = true;
      port = internalPort;
      settings.allowCustomJmapEndpoint = true;
      # Password "admin"
      admin.passwordHashFile = pkgs.writeText "bulwark-admin" ''
        $scrypt$N=16384,r=8,p=1$p+G5gy2J4oeH/2r1ej7mjJzCDVMdBp9oTQ2Jq0wuJfY=$NYYjzIGt31IUUhqWTE44nHVwhE/ycpqagBK9TY1CA+3ga7V0TFujUE2AbgwoTlZBjSxlFKRVqMT7jzb8lCMU/Q==
      '';
      plugins = with pkgs.bulwark-plugins; [
        {
          package = ai-assistant;
        }
      ];
    };
  };

  extraPythonPackages = p: [
    p.requests
  ];

  testScript = ''
    import json, requests

    machine.wait_for_unit("bulwark")
    machine.wait_for_open_port(${toString internalPort})

    status = machine.succeed("curl -f http://localhost:${toString internalPort}/api/health")
    assert json.loads(status)["status"] == "healthy", "The fetched config does not match"

    with subtest("Verify plugin signatures"):
      admin_session = requests.Session()
      admin_session.post("http://localhost:${toString forwardedPort}/api/admin/auth", json = {"password": "admin"})
      plugin_signing = admin_session.get("http://localhost:${toString forwardedPort}/api/admin/plugin-signing")
      assert plugin_signing.json()["refused"] == [], "Some plugins are not signed correctly"

    machine.wait_until_succeeds("journalctl -u bulwark | grep -q 'scheduler not started'")
    machine.fail("journalctl -u bulwark | grep -q 'init skipped'")
  '';
}
