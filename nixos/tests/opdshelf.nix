{ lib, ... }:

{
  name = "opdshelf";
  meta.maintainers = with lib.maintainers; [ skilletfun ];

  nodes.machine.services.opdshelf.enable = true;

  testScript = ''
    machine.wait_for_unit("opdshelf.service")
    machine.wait_for_open_port(3000)
    machine.succeed("curl --fail http://localhost:3000/")
  '';
}
