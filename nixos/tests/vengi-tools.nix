{ pkgs, ... }:
{
  name = "vengi-tools";
  meta = with pkgs.lib.maintainers; {
    maintainers = [
      fgaz
      iedame
    ];
  };

  nodes.machine =
    { config, pkgs, ... }:
    {
      imports = [
        ./common/x11.nix
      ];

      services.xserver.enable = true;
      # voxedit runs out of memory with the default 1 GiB
      virtualisation.memorySize = 2048;
      environment.systemPackages = [ pkgs.vengi-tools ];
    };

  enableOCR = true;

  testScript = ''
    machine.wait_for_x()
    machine.execute("vengi-voxedit >&2 &")
    machine.wait_for_window("voxedit")
    # Let the window load fully
    machine.sleep(15)
    machine.screenshot("screen")
  '';
}
