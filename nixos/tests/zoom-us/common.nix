{ lib, pkgs, ... }:
{
  meta = { inherit (pkgs.zoom-us.meta) maintainers; };

  nodes.machine.programs.zoom-us.enable = true;

  testScript = lib.mkBefore (lib.readFile ./helpers.py);
}
