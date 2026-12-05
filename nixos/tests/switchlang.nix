{ lib, pkgs, ... }:
let
  socketClient = pkgs.writers.writePython3 "switchlang-socket-client" { } ''
    import json
    import socket
    import sys

    sock_path = sys.argv[1]
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as conn:
        conn.settimeout(5.0)
        conn.connect(sock_path)
        msg = {"version": 1, "op": "update", "context": None}
        payload = json.dumps(msg) + "\n"
        conn.sendall(payload.encode("utf-8"))
        with conn.makefile("rb") as reader:
            line = reader.readline(65536)
    response = json.loads(line.decode("utf-8"))
    print(json.dumps(response))
  '';
in
{
  name = "switchlang";

  meta.maintainers = with lib.maintainers; [ Bumblebee621 ];

  nodes = {
    machine = {
      users.users = {
        alice.isNormalUser = true;
        bob.isNormalUser = true;
      };

      services.switchlang = {
        enable = true;
        user = "alice";
      };
    };

    keyd = {
      users.users.alice.isNormalUser = true;

      services.keyd = {
        enable = true;
        keyboards.default.ids = [
          "*"
          "-5357:4c47"
        ];
      };

      services.switchlang = {
        enable = true;
        user = "alice";
      };
    };
  };

  testScript = ''
    import json

    start_all()

    with subtest("standalone switchlang service startup and isolation"):
        machine.wait_for_unit("switchlang-device-permissions.service")
        machine.wait_for_unit("switchlang-input.service")
        machine.wait_for_file("/run/switchlang/control.sock")

        stat_out = machine.succeed("stat -c '%U:%G %a' /run/switchlang/control.sock").strip()
        assert stat_out == "switchlang:switchlang-client 660", f"unexpected socket stat: {stat_out}"

        alice_groups = set(machine.succeed("id -nG alice").split())
        assert "switchlang-client" in alice_groups, f"alice missing switchlang-client: {alice_groups}"
        assert "input" not in alice_groups, f"alice should not be in input: {alice_groups}"
        assert "switchlang-input" not in alice_groups, f"alice should not be in switchlang-input: {alice_groups}"

        svc_groups = set(machine.succeed("id -nG switchlang").split())
        assert "switchlang-input" in svc_groups, f"switchlang missing switchlang-input: {svc_groups}"

        bob_groups = set(machine.succeed("id -nG bob").split())
        assert "switchlang-client" not in bob_groups, f"bob should not be in switchlang-client: {bob_groups}"

        # Unauthorized user must be denied access to the control socket
        machine.fail("su -s /bin/sh bob -c '${socketClient} /run/switchlang/control.sock'")

        # Authorized user gets a valid inactive_session protocol response
        raw_reply = machine.succeed("su -s /bin/sh alice -c '${socketClient} /run/switchlang/control.sock'")
        reply = json.loads(raw_reply)
        assert reply["status"] == "inactive_session", f"unexpected status: {reply}"
        assert reply["active"] is False, f"expected inactive without graphical session: {reply}"

        # User service unit and session environment variables
        user_unit = machine.succeed("cat /etc/systemd/user/switchlang.service")
        assert "ConditionUser=alice" in user_unit, f"missing ConditionUser: {user_unit}"
        assert "ConditionEnvironment=HYPRLAND_INSTANCE_SIGNATURE" in user_unit, f"missing Hyprland condition: {user_unit}"
        env_out = machine.succeed("su - alice -c 'printf \"%s|%s\" \"$SWITCHLANG_SERVICE_SOCKET\" \"$SWITCHLANG_AUTOSTART_MANAGED\"'")
        assert env_out == "/run/switchlang/control.sock|1", f"unexpected session env: {env_out}"

    with subtest("composability with services.keyd and hardware.uinput"):
        keyd.wait_for_unit("switchlang-device-permissions.service")
        keyd.wait_for_unit("keyd.service")
        keyd.wait_for_unit("switchlang-input.service")
        keyd.wait_for_file("/run/switchlang/control.sock")

        svc_groups = set(keyd.succeed("id -nG switchlang").split())
        assert "switchlang-input" in svc_groups, f"switchlang missing switchlang-input: {svc_groups}"
        assert "uinput" in svc_groups, f"switchlang missing uinput with hardware.uinput enabled: {svc_groups}"

        keyd_groups = set(
            keyd.succeed("systemctl show -p SupplementaryGroups --value keyd.service").split()
        )
        assert {"input", "uinput", "switchlang-input"}.issubset(keyd_groups), (
            f"keyd SupplementaryGroups clobbered: {keyd_groups}"
        )

        svc_env = keyd.succeed("systemctl show -p Environment --value switchlang-input.service")
        assert "SWITCHLANG_LINUX_KEYBOARD_NAME=keyd virtual keyboard" in svc_env, (
            f"missing auto keyboardName for keyd: {svc_env}"
        )
  '';
}
