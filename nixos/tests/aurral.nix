{ lib, pkgs, ... }:
{
  name = "aurral";
  meta = with lib.maintainers; {
    maintainers = [ hougo ];
  };

  nodes = {
    machine =
      { pkgs, ... }:
      {
        services.aurral = {
          enable = true;
          plugins = [ pkgs.aurralPlugins.lidarr ];
          environment = {
            LIBRARY_FOLDER = "/var/lib/aurral-music";
          };
        };
      };
  };

  testScript = ''
    import json
    import shlex

    start_all()

    machine.wait_for_unit("aurral.service")
    machine.wait_for_open_port(3001)

    machine.succeed('curl --fail http://localhost:3001/api/health')
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    machine.succeed('curl --fail http://localhost:3001/')
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    machine.succeed('curl --fail http://localhost:3001/')
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    api = "http://localhost:3001/api"
    credentials = json.dumps({"authUser": "admin", "authPassword": "test-password"})
    account = machine.succeed(f"curl -fsS --json {shlex.quote(credentials)} {api}/onboarding/complete")
    auth = f"Authorization: Bearer {json.loads(account)['token']}"

    with subtest("Connect advertises a LAN address"):
        status = machine.succeed(f"curl -fsS -H '{auth}' {api}/connect")
        assert json.loads(status)["lanHints"], status

    with subtest("Packaged and user-installed plugins coexist"):
        machine.succeed(
            "runuser -u aurral -- cp -r --no-preserve=mode "
            "${pkgs.aurralPlugins.setlists} /var/lib/aurral/plugins/setlists"
        )
        plugins = machine.succeed(f"curl -fsS -H '{auth}' {api}/plugins")
        installed = {p["id"]: p for p in json.loads(plugins)["plugins"]}
        assert installed["setlists"]["manifest"]["name"] == "Setlists"
        lidarr = installed["lidarr"]
        assert lidarr["manifest"]["name"] == "Lidarr"
        assert not lidarr["enabled"]
        machine.succeed(f"curl -fsS -X DELETE -H '{auth}' {api}/plugins/setlists")
        machine.fail(f"curl -fsS -X DELETE -H '{auth}' {api}/plugins/lidarr")
  '';
}
