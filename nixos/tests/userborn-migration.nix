{ lib, ... }:

# Verifies that switching from update-users-groups.pl to userborn honours
# /var/lib/nixos/{uid,gid}-map, auto-subuid-map and declarative-{users,groups},
# so removed users keep their ids reserved and are not reassigned, and
# subordinate id allocations survive the migration.

{
  name = "userborn-migration";

  meta.maintainers = with lib.maintainers; [ rvdp ];

  nodes.machine = {
    services.userborn.enable = false;
    systemd.sysusers.enable = false;
    users.mutableUsers = true;

    users.users = {
      survivor = {
        isNormalUser = true;
        autoSubUidGidRange = true;
      };
      ghost = {
        isNormalUser = true;
      };
      intruder = {
        isNormalUser = true;
        # Only created under userborn. Must not get ghost's old uid.
        enable = lib.mkDefault false;
      };
    };

    specialisation = {
      # Still perl-managed. ghost is removed but kept in uid-map.
      base-ghost-removed.configuration = {
        users.users.ghost.enable = lib.mkForce false;
      };

      # Switch to userborn with ghost gone and a new unpinned user.
      userborn.configuration = {
        services.userborn.enable = lib.mkForce true;
        users.users.ghost.enable = lib.mkForce false;
        users.users.intruder.enable = true;
      };

      # ghost re-added under userborn. Must keep its original uid.
      userborn-revived.configuration = {
        services.userborn.enable = lib.mkForce true;
        users.users.intruder.enable = true;
      };

      # The migration service must be removable from the closure.
      userborn-without-import.configuration = {
        services.userborn.enable = lib.mkForce true;
        services.userborn.importLegacyState = false;
        users.users.intruder.enable = true;
      };

      # userborn bind-mounts the password files read-only.
      userborn-immutable.configuration = {
        services.userborn.enable = lib.mkForce true;
        users.mutableUsers = lib.mkForce false;
        users.allowNoPasswordLogin = true;
        users.users.intruder.enable = true;
      };
    };
  };

  testScript =
    # python
    ''
      import json

      machine.wait_for_unit("multi-user.target")

      def uid(name: str) -> int:
          return int(machine.succeed(f"id --user {name}").strip())

      def switch(specialisation: str) -> None:
          machine.succeed(
              f"/run/booted-system/specialisation/{specialisation}/bin/switch-to-configuration switch 2>&1 | tee /dev/stderr"
          )

      with subtest("perl: capture allocated state"):
          survivor_uid = uid("survivor")
          ghost_uid = uid("ghost")

          uid_map = json.loads(machine.succeed("cat /var/lib/nixos/uid-map"))
          t.assertEqual(uid_map["ghost"], ghost_uid)
          t.assertEqual(uid_map["survivor"], survivor_uid)

          survivor_subuid = machine.succeed("grep '^survivor:' /etc/subuid").strip()
          auto_subuid_map = json.loads(machine.succeed("cat /var/lib/nixos/auto-subuid-map"))
          t.assertEqual(auto_subuid_map["survivor"], int(survivor_subuid.split(":")[1]))

      with subtest("perl: remove ghost"):
          switch("base-ghost-removed")
          machine.fail("getent passwd ghost")

          uid_map = json.loads(machine.succeed("cat /var/lib/nixos/uid-map"))
          t.assertEqual(
              uid_map["ghost"], ghost_uid, "perl script must retain removed users in uid-map"
          )

      with subtest("userborn: legacy state is imported"):
          # The import only runs while the previous config is absent.
          machine.fail("test -e /etc/previous-userborn.json")
          switch("userborn")
          machine.succeed("test -e /etc/previous-userborn.json")

          # ghost must be a locked stub with its original uid.
          ghost_passwd = machine.succeed("getent passwd ghost").strip()
          t.assertEqual(
              int(ghost_passwd.split(":")[2]),
              ghost_uid,
              f"ghost stub has wrong uid: {ghost_passwd}",
          )
          ghost_shadow = machine.succeed("getent shadow ghost").strip()
          t.assertTrue(
              ghost_shadow.split(":")[1].startswith("!"),
              f"ghost stub is not locked: {ghost_shadow}",
          )

          # previous-userborn.json is replaced by ExecStartPost after use,
          # so check the journal instead.
          machine.succeed(
              "journalctl -u userborn-import-legacy.service --grep 'synthesised.*previous-userborn.json'"
          )

      with subtest("userborn: subid allocations survive the migration"):
          t.assertEqual(
              machine.succeed("grep '^survivor:' /etc/subuid").strip(),
              survivor_subuid,
              "survivor's subuid range changed across migration",
          )
          t.assertEqual(
              machine.succeed("grep '^survivor:' /etc/subgid").strip(),
              survivor_subuid,
              "survivor's subgid range changed across migration",
          )

      with subtest("userborn: no uid collision for new user"):
          intruder_uid = uid("intruder")
          t.assertNotEqual(
              intruder_uid,
              ghost_uid,
              "intruder was allocated ghost's old uid; migration failed to reserve it",
          )
          t.assertEqual(uid("survivor"), survivor_uid, "survivor uid changed across migration")

      with subtest("userborn: revival keeps original uid"):
          switch("userborn-revived")
          t.assertEqual(
              uid("ghost"),
              ghost_uid,
              "ghost was not revived with its original uid",
          )

      with subtest("idempotency"):
          machine.succeed("systemctl restart userborn-import-legacy.service")
          result = machine.succeed(
              "systemctl show -p ConditionResult userborn-import-legacy.service"
          ).strip()
          t.assertEqual(result, "ConditionResult=no")

      with subtest("import is skipped if an older userborn module already ran"):
          machine.succeed("mkdir /var/lib/userborn", "rm /etc/previous-userborn.json")
          machine.succeed("systemctl restart userborn-import-legacy.service")
          result = machine.succeed(
              "systemctl show -p ConditionResult userborn-import-legacy.service"
          ).strip()
          t.assertEqual(result, "ConditionResult=no")
          machine.succeed("rmdir /var/lib/userborn")

      with subtest("import does not seed subid ranges that are in use"):
          start = survivor_subuid.split(":")[1]
          machine.succeed(
              f"sed -i 's/^{{/{{\"removed\":{start},/' /var/lib/nixos/auto-subuid-map"
          )
          machine.succeed("rm /etc/previous-userborn.json")
          machine.succeed("systemctl restart userborn-import-legacy.service userborn.service")
          machine.fail("grep '^removed:' /etc/subuid /etc/subgid")
          t.assertEqual(
              machine.succeed("grep '^survivor:' /etc/subuid").strip(), survivor_subuid
          )

      with subtest("legacy import service can be excluded"):
          switch("userborn-without-import")
          machine.fail("systemctl cat userborn-import-legacy.service")

      with subtest("legacy import reruns over read-only password files"):
          switch("userborn-immutable")
          machine.succeed("findmnt --noheadings --options ro /etc/group")
          machine.succeed(
              "sed -i 's/^{/{\"phantom\":4242,/' /var/lib/nixos/gid-map",
              "rm /etc/previous-userborn.json",
          )
          machine.succeed("systemctl restart userborn-import-legacy.service")
          machine.wait_for_unit("userborn.service")
          t.assertEqual(machine.succeed("getent group phantom").strip(), "phantom:x:4242:")
          machine.succeed("findmnt --noheadings --options ro /etc/group")
    '';
}
