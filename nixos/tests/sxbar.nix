{ pkgs, ... }:
{
  name = "sxbar";

  nodes.machine = {
    imports = [ ./common/x11.nix ];
    environment.systemPackages = [ pkgs.sxbar ];
  };

  testScript = ''
    start_all()
    machine.wait_for_x()
    machine.execute("sxbar >&2 &")
    machine.wait_for_window("^sxbar$")
  '';
}
