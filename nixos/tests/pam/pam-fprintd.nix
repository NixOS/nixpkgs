{
  name = "pam-fprintd";

  nodes.machine =
    { pkgs, ... }:
    {
      services.fprintd.enable = true;
      security.polkit.enable = true;

      users.users.alice = {
        isNormalUser = true;
        password = "foobar";
        extraGroups = [ "wheel" ];
      };

      # The VM has no fingerprint reader. Use libfprint's virtual one, which
      # the test controls through this socket.
      systemd.services.fprintd = {
        environment.FP_VIRTUAL_DEVICE = "/run/fprintd/reader.sock";
        serviceConfig.RuntimeDirectory = "fprintd";
      };

      environment.systemPackages = [ pkgs.socat ];

      specialisation = {
        disabled.configuration.services.fprintd.enablePam = false;
        sudo.configuration.security.pam.services.sudo.fprintAuth = true;
      };
    };

  testScript = ''
    def check_fingerprint_pam_services(system, expected):
        files = machine.succeed(f"grep -l pam_fprintd.so {system}/etc/pam.d/* || true")
        actual = {file.rsplit("/", 1)[-1] for file in files.split()}
        assert actual == expected, f"expected {expected}, got {actual}"

    # The connection fails until a program asks for a finger.
    def touch_reader():
        machine.wait_until_succeeds(
            "printf 'SCAN right-index-finger' | socat - UNIX-CONNECT:/run/fprintd/reader.sock", timeout=20
        )

    # Act like a program that tries to get root without the user noticing.
    background_sudo = "su - alice -c 'sudo touch /root/pwned'"

    machine.wait_for_unit("multi-user.target")

    with subtest("Only logins and lockers accept fingerprints by default"):
        machine.succeed(
            "test -e /run/current-system/etc/pam.d/sudo",
            "test -e /run/current-system/etc/pam.d/polkit-1",
        )
        check_fingerprint_pam_services("/run/current-system", {"login", "vlock"})

    with subtest("enablePam = false disables fingerprints in logins and lockers"):
        machine.succeed("test -e /run/current-system/specialisation/disabled/etc/pam.d/login")
        check_fingerprint_pam_services("/run/current-system/specialisation/disabled", set())

    with subtest("Enroll a finger"):
        machine.succeed("fprintd-enroll alice > /tmp/enroll.log 2>&1 &")
        for _ in range(5):
            touch_reader()
        machine.wait_until_succeeds("grep enroll-completed /tmp/enroll.log", timeout=30)

    with subtest("Log in with a fingerprint"):
        machine.send_key("alt-f2")
        machine.wait_for_unit("getty@tty2.service")
        machine.wait_until_tty_matches("2", "login: ")
        machine.send_chars("alice\n")
        machine.wait_until_tty_matches("2", "finger")
        touch_reader()
        machine.wait_until_succeeds("pgrep -u alice bash")

    with subtest("sudo in the background does not ask for a fingerprint"):
        output = machine.fail(f"{background_sudo} 2>&1")
        assert "a password is required" in output, output
        assert "finger" not in output, output

    with subtest("sudo accepts a fingerprint after opting in"):
        machine.succeed("/run/current-system/specialisation/sudo/bin/switch-to-configuration test")
        check_fingerprint_pam_services("/run/current-system", {"login", "vlock", "sudo"})
        machine.succeed(f"{background_sudo} > /tmp/sudo.log 2>&1 &")
        touch_reader()
        machine.wait_for_file("/root/pwned")
  '';
}
