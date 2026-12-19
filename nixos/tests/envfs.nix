{
  pkgs,
  ...
}:

let
  pythonShebang = pkgs.writeScript "python-shebang" ''
    #!/usr/bin/python
    print("OK")
  '';

  bashShebang = pkgs.writeScript "bash-shebang" ''
    #!/usr/bin/bash
    echo "OK"
  '';
in
{
  name = "envfs";

  nodes.machine = {
    services.envfs.enable = true;
    specialisation.extraFallback.configuration.services.envfs.extraFallbackPathCommands = ''
      ln -s ${pkgs.hello}/bin/hello $out/hello
    '';
  };

  testScript = ''
    start_all()
    machine.wait_until_succeeds("mountpoint -q /usr/bin/")
    machine.succeed(
        "PATH=${pkgs.coreutils}/bin /usr/bin/cp --version",
        # check fallback paths
        "PATH= /usr/bin/sh --version",
        "PATH= /usr/bin/env --version",
        "PATH= test -e /usr/bin/sh",
        "PATH= test -e /usr/bin/env",
        "PATH= /bin/sh --version",
        # also picks up PATH that was set after execve
        "! /usr/bin/hello",
        "PATH=${pkgs.hello}/bin /usr/bin/hello",
    )

    out = machine.succeed("PATH=${pkgs.python3}/bin ${pythonShebang}")
    print(out)
    assert out == "OK\n"

    out = machine.succeed("PATH=${pkgs.bash}/bin ${bashShebang}")
    print(out)
    assert out == "OK\n"

    assert "Tainted" not in machine.succeed("systemctl status")

    with subtest("/bin is a symlink to usr/bin"):
        machine.succeed("test \"$(readlink /bin)\" = usr/bin")

    with subtest("tmpfiles migrates a /bin directory to a symlink"):
        machine.succeed("rm /bin && mkdir /bin")
        machine.succeed("systemctl restart systemd-tmpfiles-resetup.service")
        machine.succeed("test \"$(readlink /bin)\" = usr/bin")
        machine.succeed("PATH= /bin/sh --version")

    with subtest("switching applies a new fallback path to the running mount"):
        machine.fail("PATH= /usr/bin/hello")
        machine.succeed("/run/current-system/specialisation/extraFallback/bin/switch-to-configuration test")
        machine.succeed("PATH= /usr/bin/hello")

    with subtest("initrd migrates a /bin directory to a symlink"):
        machine.succeed("rm /bin && mkdir /bin")
        machine.shutdown()
        machine.start()
        machine.wait_until_succeeds("mountpoint -q /usr/bin/")
        machine.succeed("test \"$(readlink /bin)\" = usr/bin")
        assert "Tainted" not in machine.succeed("systemctl status")
  '';
}
