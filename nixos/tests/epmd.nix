{
  name = "epmd";

  nodes.machine.services.epmd.enable = true;

  testScript = { nodes, ... }: ''
    machine.wait_for_unit("epmd.socket")
    machine.succeed("${nodes.machine.services.epmd.package}/bin/epmd -names | grep -Fx 'epmd: up and running on port 4369 with data:'")
    machine.wait_for_unit("epmd.service")
  '';
}
