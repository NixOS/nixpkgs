{ pkgs, ... }:
{
  name = "kbfs";
  meta.maintainers = pkgs.kbfs.meta.maintainers;

  nodes.machine = {
    imports = [ ./common/user-account.nix ];

    services.kbfs = {
      enable = true;
      enableRedirector = true;
    };
  };

  testScript =
    { nodes, ... }:
    let
      uid = toString nodes.machine.users.users.alice.uid;
    in
    ''
      import json

      machine.start()

      machine.succeed("loginctl enable-linger alice")
      machine.wait_for_unit("user@${uid}.service")

      machine.wait_for_unit("keybase.service", "alice")
      machine.wait_for_open_unix_socket("/run/user/${uid}/keybase/keybased.sock")
      machine.wait_for_unit("kbfs.service", "alice")
      machine.wait_for_unit("keybase-redirector.service", "alice")

      with subtest("keybase daemon answers status"):
          machine.succeed("su - alice -c 'XDG_RUNTIME_DIR=/run/user/${uid} keybase status'")

      with subtest("kbfsfuse mounts ~/keybase and serves virtual status files"):
          machine.wait_until_succeeds("findmnt /home/alice/keybase")
          status = json.loads(
              machine.succeed("su - alice -c 'cat /home/alice/keybase/.kbfs_status'")
          )
          assert "IsConnected" in status, f"unexpected .kbfs_status: {status}"

      with subtest("keybase-redirector routes /keybase per caller UID"):
          machine.wait_until_succeeds("findmnt /keybase")
          alice_entries = machine.succeed("su - alice -c 'ls /keybase'").split()
          for expected in ["private", "public", "team"]:
              assert expected in alice_entries, f"{expected} missing from /keybase: {alice_entries}"
          redir_status = json.loads(
              machine.succeed("su - alice -c 'cat /keybase/.kbfs_status'")
          )
          assert "IsConnected" in redir_status, f"unexpected /keybase/.kbfs_status: {redir_status}"

          bob_entries = machine.succeed("su - bob -c 'ls /keybase'").split()
          assert bob_entries == ["KBFS_NOT_RUNNING"], f"unexpected /keybase for bob: {bob_entries}"

      with subtest("stopping kbfs.service cleanly unmounts ~/keybase via fusermount3"):
          machine.systemctl("stop kbfs.service", "alice")
          machine.wait_until_fails("findmnt /home/alice/keybase")
    '';
}
