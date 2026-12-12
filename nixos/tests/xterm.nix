{ pkgs, ... }:
{
  name = "xterm";

  nodes.machine = {
    imports = [ ./common/x11.nix ];
    services.xserver.desktopManager.xterm.enable = false;
    environment.systemPackages = [ pkgs.xclip ];
  };

  testScript = ''
    machine.wait_for_x()

    with subtest("Paste UTF-8 text into an ISO-8859-5 application"):
        machine.succeed(
            "DISPLAY=:0 xterm -en ISO-8859-5 "
            "-e sh -c 'head -n 1 > /tmp/paste' >&2 &"
        )
        machine.wait_for_file("/tmp/paste")
        machine.succeed("echo Ў | DISPLAY=:0 xclip >&2")
        machine.send_key("shift-insert")
        machine.wait_until_succeeds("test -s /tmp/paste")

        pasted = machine.succeed("od -An -tx1 /tmp/paste").strip()
        t.assertEqual(pasted, "Ў\n".encode("iso8859-5").hex(" "))

    with subtest("Check XTERM_VERSION in the shell"):
        machine.succeed("DISPLAY=:0 xterm -title testterm -class testterm -fullscreen >&2 &")
        machine.sleep(2)
        machine.send_chars("echo $XTERM_VERSION >> /tmp/xterm_version\n")
        machine.wait_for_file("/tmp/xterm_version")
        assert "${pkgs.xterm.version}" in machine.succeed("cat /tmp/xterm_version")
        machine.screenshot("window")
  '';
}
