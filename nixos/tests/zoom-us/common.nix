{ lib, pkgs, ... }:
{
  meta = { inherit (pkgs.zoom-us.meta) maintainers; };

  nodes.machine.programs.zoom-us.enable = true;

  testScript = lib.mkBefore (
    { nodes, ... }:
    let
      # Not pkgs.zoom-us, which lacks the module's overrides.
      zoom = lib.findFirst (
        p: lib.getName p == "zoom"
      ) (throw "zoom is not in environment.systemPackages") nodes.machine.environment.systemPackages;
    in
    lib.replaceStrings [ "@zoomFhsenv@" ] [ "${zoom.fhsenv}" ] (lib.readFile ./helpers.py)
  );
}
