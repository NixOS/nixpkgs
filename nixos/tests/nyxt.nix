{
  pkgs,
  lib,
  ...
}:
{
  name = "nyxt";

  meta.maintainers = with lib.maintainers; [ ethancedwards8 ];

  nodes.machine = {
    imports = [
      ./common/user-account.nix
      ./common/x11.nix
    ];

    # Chromium's sandbox requires an unprivileged user.
    test-support.displayManager.auto.user = "alice";
    environment.variables.XAUTHORITY = "/home/alice/.Xauthority";
    environment.systemPackages = with pkgs; [ nyxt ];

    # not enough memory for the allocation
    virtualisation.memorySize = 2048;
  };

  enableOCR = true;

  testScript =
    { nodes, ... }:
    ''
      start_all()
      machine.wait_for_x()

      with subtest("Wait until Nyxt has finished loading the Valgrind docs page"):
        machine.execute("runuser -u alice -- xterm -e nyxt file://${pkgs.valgrind.doc}/share/doc/valgrind/html/index.html >&2 &")
        machine.wait_for_text("Valgrind Documentation")
    '';
}
