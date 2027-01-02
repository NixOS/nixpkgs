{ lib, ... }:
{
  name = "jay";
  meta.maintainers = with lib.maintainers; [
    evilboi123
    uku3lig
  ];

  nodes.machine = {
    imports = [ ../modules/profiles/minimal.nix ];
    programs.jay.enable = true;
  };

  testScript =
    { nodes, ... }:
    let
      sessions = nodes.machine.services.displayManager.sessionPackages;
    in
    ''
      machine.wait_for_unit("multi-user.target")
      machine.succeed("test -x /run/current-system/sw/bin/jay")
      machine.succeed("test -f ${builtins.head sessions}/share/wayland-sessions/jay.desktop")
      machine.succeed("test -f /run/current-system/sw/share/xdg-desktop-portal/jay-portals.conf")
      machine.succeed("test -f /run/current-system/sw/share/xdg-desktop-portal/portals/jay.portal")
    '';
}
