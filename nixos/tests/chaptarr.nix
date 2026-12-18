{ lib, ... }:
{
  name = "chaptarr";
  meta.maintainers = with lib.maintainers; [ iacapuca ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.chaptarr.enable = true;
    };

  testScript = ''
    machine.wait_for_unit("chaptarr.service")
    machine.wait_for_open_port(8789)
    machine.succeed("curl --fail http://localhost:8789/ping")
  '';
}
