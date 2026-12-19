{ lib, ... }:
{
  name = "trek";
  meta.maintainers = with lib.maintainers; [ charludo ];

  nodes.machine = {
    services.trek.enable = true;
  };

  testScript = ''
    machine.wait_for_unit("trek.service")
    machine.wait_for_open_port(3000)
    machine.succeed("curl --fail http://localhost:3000/api/health")
    machine.succeed("curl --fail http://localhost:3000/ | grep -i '<title>'")
  '';
}
