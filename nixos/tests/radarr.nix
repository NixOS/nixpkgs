{ lib, ... }:

{
  name = "radarr";
  meta.maintainers = [ ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.radarr = {
        enable = true;
        settings.auth.apikey = "radarrnixostest";
      };
    };

  testScript =
    { nodes, ... }:
    ''
      import json

      machine.wait_for_unit("radarr.service")
      machine.wait_for_open_port(7878)
      machine.succeed("curl --fail http://localhost:7878/")

      with subtest("Radarr leaves updates to Nix"):
        status = json.loads(machine.succeed("curl --fail --header 'X-Api-Key: ${nodes.machine.services.radarr.settings.auth.apikey}' http://localhost:7878/api/v3/system/status"))
        assert status["packageUpdateMechanism"] == "external", status
    '';
}
