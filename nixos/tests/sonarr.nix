{ lib, ... }:

{
  name = "sonarr";
  meta.maintainers = [ ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.sonarr = {
        enable = true;
        settings.auth.apikey = "sonarrnixostest";
      };
    };

  testScript =
    { nodes, ... }:
    ''
      import json

      machine.wait_for_unit("sonarr.service")
      machine.wait_for_open_port(8989)
      machine.succeed("curl --fail http://localhost:8989/")

      with subtest("Sonarr leaves updates to Nix"):
        status = json.loads(machine.succeed("curl --fail --header 'X-Api-Key: ${nodes.machine.services.sonarr.settings.auth.apikey}' http://localhost:8989/api/v3/system/status"))
        assert status["packageUpdateMechanism"] == "external", status
    '';
}
