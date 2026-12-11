{ pkgs, ... }:
{
  name = "systemd-no-tainted";

  nodes.machine = { };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    with subtest("systemctl should not report tainted with unmerged-usr"):
        output = machine.succeed("systemctl status")
        print(output)
        assert "Tainted" not in output
        assert "unmerged-usr" not in output
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    with subtest("initrd should not report tainted"):
        output = machine.succeed("journalctl --boot --output=cat _PID=1")
        assert "System is tainted" not in output

    with subtest("activation migrates a /bin directory to a symlink"):
        machine.succeed("rm /bin && mkdir /bin && ln -s /usr/bin/sh /bin/sh")
        machine.succeed("/run/current-system/activate")
        machine.succeed("test \"$(readlink /bin)\" = usr/bin")
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';
}
