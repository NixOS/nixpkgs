{ lib, pkgs, ... }:

let
  readyFile = "/tmp/reader-ready";
  resultFile = "/tmp/reader-result";
  commandFile = "/tmp/makima-command";

  reader = pkgs.writeShellScript "makima-test-reader" ''
    touch ${readyFile}
    read -r -N "$1" chars
    printf '%s' "$chars" > ${resultFile}.tmp
    mv ${resultFile}.tmp ${resultFile}
  '';

  keyboard = {
    remap.KEY_A = [ "KEY_B" ];
    commands.KEY_F12 = [ "touch ${commandFile}" ];
  };
in
{
  name = "makima";

  meta.maintainers = with lib.maintainers; [ yiyu ];

  nodes.machine = {
    users.users.alice = {
      isNormalUser = true;
      linger = true;
    };

    services.makima = {
      enable = true;
      user = "alice";
      # Whichever keyboard QEMU sends the keys to
      devices = lib.genAttrs [
        "AT Translated Set 2 keyboard"
        "QEMU QEMU USB Keyboard"
        "QEMU Virtio Keyboard"
      ] (_: keyboard);
    };
  };

  testScript = ''
    machine.wait_for_unit("user@1000.service")

    with subtest("makima waits for the session environment"):
        machine.wait_until_succeeds("journalctl -u makima.service | grep 'Exiting Makima'")
        machine.systemctl("set-environment XDG_SESSION_TYPE=tty", "alice")
        machine.wait_until_succeeds("grep 'Makima Virtual Keyboard' /proc/bus/input/devices")

    with subtest("makima remaps keys"):
        machine.succeed("openvt -sw -- ${reader} 2 >&2 &")
        machine.wait_for_file("${readyFile}")
        machine.send_key("a")
        machine.send_key("c")
        machine.wait_for_file("${resultFile}")
        machine.succeed("[ \"$(cat ${resultFile})\" = bc ]")

    with subtest("makima runs commands as the user"):
        machine.send_key("f12")
        machine.wait_for_file("${commandFile}")
        machine.succeed("[ \"$(stat -c %U ${commandFile})\" = alice ]")
  '';
}
