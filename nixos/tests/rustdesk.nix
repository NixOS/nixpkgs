{
  pkgs,
  ...
}:

{
  name = "rustdesk";

  meta.maintainers = with pkgs.lib.maintainers; [ knightfemale ];

  nodes.machine =
    { ... }:
    {
      programs.rustdesk.enable = true;
    };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("rustdesk.service")

    # The service must stay up, not just start.
    machine.sleep(5)
    machine.succeed("systemctl is-active --quiet rustdesk.service")

    machine.succeed("${pkgs.rustdesk-flutter}/bin/rustdesk --version")
    machine.succeed("test -e /dev/uinput")
  '';
}
