{ pkgs, ... }:
{
  name = "vengi-tools";
  meta = with pkgs.lib.maintainers; {
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ fgaz ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ fgaz ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    maintainers = [
      fgaz
      iedame
    ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    maintainers = [ fgaz ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nodes.machine =
    { config, pkgs, ... }:
    {
      imports = [
        ./common/x11.nix
      ];

      services.xserver.enable = true;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      # voxedit runs out of memory with the default 1 GiB
      virtualisation.memorySize = 2048;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      # voxedit runs out of memory with the default 1 GiB
      virtualisation.memorySize = 2048;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
