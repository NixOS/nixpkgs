{ lib, ... }:
{
  name = "spliit";
  meta.maintainers = with lib.maintainers; [ n3tcat ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.spliit = {
        enable = true;
        settings = {
          BASE_URL = "http://spliit.example.com";
          ENABLE_GROUP_DELETION = true;
        };
        environmentFile = pkgs.writeText "spliit.env" ''
          CRON_SECRET=secret
        '';
      };
    };

  testScript = ''
    import json

    url = "http://localhost:3000"


    def trpc(procedure, args):
        res = machine.succeed(f"curl -sSf {args} '{url}/api/trpc/{procedure}'")
        return json.loads(res)["result"]["data"]["json"]


    machine.wait_for_unit("spliit.service")
    machine.wait_until_succeeds(f"curl -sSf {url}/api/health/readiness")

    with subtest("settings are applied at run time"):
        machine.succeed(f"curl -sSf {url}/robots.txt | grep -F http://spliit.example.com")

    with subtest("groups can be created and persist"):
        group = {
            "name": "Road trip",
            "currency": "$",
            "currencyCode": "USD",
            "participants": [{"name": "Alice"}, {"name": "Bob"}],
        }
        body = json.dumps({"json": {"groupFormValues": group}})
        group_id = trpc("groups.create", f"--json '{body}'")["groupId"]

        machine.systemctl("restart spliit.service")
        machine.wait_until_succeeds(f"curl -sSf {url}/api/health/readiness")

        query = json.dumps({"json": {"groupId": group_id}})
        res = trpc("groups.get", f"-G --data-urlencode 'input={query}'")
        assert res["group"]["name"] == "Road trip", res
        machine.succeed(f"curl -sSfL {url}/groups/{group_id} | grep -F 'Road trip'")

    with subtest("deleted groups are purged by the timer"):
        machine.succeed("systemctl is-active spliit-purge.timer")
        body = json.dumps({"json": {"groupId": group_id, "groupName": "Road trip"}})
        machine.succeed(f"curl -sSf --json '{body}' {url}/api/trpc/groups.delete")

        def sql(query):
            return machine.succeed(
                f"sudo -u postgres psql -d spliit -tAc '{query}'"
            ).strip()

        # Within the grace period, the group is kept.
        machine.succeed("systemctl start spliit-purge.service")
        t.assertEqual(sql('SELECT count(*) FROM "Group"'), "1")

        sql('UPDATE "Group" SET "deleteAt" = now() - interval $$1 day$$')
        machine.succeed("systemctl start spliit-purge.service")
        t.assertEqual(sql('SELECT count(*) FROM "Group"'), "0")

    with subtest("images are optimized and cached"):
        machine.succeed(
            f"curl -sSf -H 'Accept: image/webp' -o /tmp/logo '{url}/_next/image?url=%2Flogo-with-text.png&w=256&q=75'",
            "head -c 12 /tmp/logo | grep -F WEBP",
            "test -n \"$(ls -A /var/cache/private/spliit/images)\"",
        )

    machine.fail("journalctl -u spliit.service | grep -iE 'ENOENT|EROFS|EACCES|failed to'")
  '';
}
