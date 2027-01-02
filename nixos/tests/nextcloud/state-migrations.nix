# Nextcloud state migrations: when enabled, backs up data before upgrades.
{ lib, pkgs, ... }:
let
  adminpass = "+CVpTwaOEktxsFc6";
  old = pkgs.nextcloud33;
  new = pkgs.nextcloud34;
  skip = pkgs.nextcloud35;
in
{
  name = "nextcloud-state-migrations";
  meta.maintainers = lib.teams.nextcloud.members;

  nodes.machine = {
    virtualisation.memorySize = 2048;
    environment.systemPackages = [
      pkgs.curl
      pkgs.jq
    ];
    services.nextcloud = {
      enable = true;
      hostName = "localhost";
      package = old;
      database.createLocally = true;
      config.dbtype = "pgsql";
    };

    specialisation = {
      new.configuration = {
        services.nextcloud.package = lib.mkForce new;
        systemd.stateMigrations.nextcloud.enable = true;
      };
      skip.configuration = {
        services.nextcloud.package = lib.mkForce skip;
        systemd.stateMigrations.nextcloud.enable = true;
      };
    };
  };

  testScript = ''
    PRE = "nextcloud-migrate-pre.service"
    BASE = "/run/booted-system"
    STAMP = "/var/lib/nextcloud/.nixos-state-migration"


    def switch(name: str | None) -> int:
        top = BASE if name is None else f"{BASE}/specialisation/{name}"
        status, out = machine.execute(f"{top}/bin/switch-to-configuration test")
        print(out)
        return status


    def installed() -> str:
        return machine.succeed(
            "nextcloud-occ status --output=json | jq -r .versionstring"
        ).strip()


    def check_sample() -> None:
        machine.succeed(
            "curl -fsS -u root:${adminpass} "
            "http://localhost/remote.php/dav/files/root/sample.txt | grep -qx hi"
        )


    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("phpfpm-nextcloud.service")
    machine.succeed(
        "NC_PASS=${adminpass} nextcloud-occ user:add root --password-from-env"
    )
    machine.succeed(
        "echo hi > /tmp/sample.txt",
        "curl -fsS -u root:${adminpass} -T /tmp/sample.txt "
        "http://localhost/remote.php/dav/files/root/sample.txt",
    )
    check_sample()
    t.assertEqual(installed(), "${old.version}")

    with subtest("the migration is disabled by default"):
        machine.fail(f"systemctl cat {PRE}")
        machine.fail(f"test -e {STAMP}")

    with subtest("a skipped major version is refused"):
        t.assertNotEqual(switch("skip"), 0)
        machine.succeed(f"journalctl -u {PRE} | grep -q 'found version ${old.version}$'")
        machine.succeed(f"journalctl -u {PRE} | grep -q 'major release series is skipped'")
        machine.fail(f"test -e {STAMP}")
        machine.fail("systemctl is-active phpfpm-nextcloud.service")
        t.assertEqual(switch(None), 0)
        t.assertEqual(installed(), "${old.version}")
        check_sample()

    with subtest("one major version upgrades after a backup"):
        t.assertEqual(switch("new"), 0)
        machine.wait_for_unit("phpfpm-nextcloud.service")
        t.assertEqual(installed(), "${new.version}")
        machine.succeed(
            "test -s /var/lib/nextcloud/backups/upgrade-${new.version}/database.dump",
            "test -s /var/lib/nextcloud/backups/upgrade-${new.version}/config.php",
            "test \"$(stat -c %a /var/lib/nextcloud/backups/upgrade-${new.version}/config.php)\" = 600",
            f"grep -qx 'previous=${old.version}' {STAMP}",
        )
        check_sample()
  '';
}
