{
  pkgs,
  lib,
  ...
}:
{
  name = "wallos";

  meta.maintainers = with lib.maintainers; [ trbn1 ];

  nodes.machine =
    { ... }:
    {
      services.wallos = {
        enable = true;
        virtualHost = "localhost";
      };
    };

  testScript = ''
    import json

    machine.wait_for_unit("multi-user.target")
    machine.wait_for_open_port(80)
    machine.wait_for_unit("phpfpm-wallos.service")

    with subtest("init created the database and its setup token"):
        machine.wait_until_succeeds("test -e /var/lib/wallos/db/wallos.db")
        machine.succeed("stat /var/lib/wallos/db/setup_token.db")

    with subtest("all job timers are scheduled"):
        machine.wait_until_succeeds(
            "[ $(systemctl list-timers --all --no-legend 'wallos-*' | wc -l) -eq 11 ]"
        )

    with subtest("a scheduled job runs end to end"):
        machine.succeed("systemctl start wallos-cleanup-reset-tokens.service")
        assert machine.succeed(
            "systemctl show -p Result --value wallos-cleanup-reset-tokens.service"
        ).strip() == "success"

    with subtest("health endpoint responds"):
        assert machine.succeed("curl -sS http://localhost/health.php").strip() == "OK"

    with subtest("bundled icon is served and the logo bind target exists"):
        machine.succeed("curl -sf -o /dev/null http://localhost/images/uploads/icons/stripe.png")
        machine.succeed("test -d /var/lib/wallos/logos")
        machine.succeed("test -d /var/lib/wallos/logos/avatars")

    with subtest("root redirects to setup on an empty database"):
        code = machine.succeed("curl -sS -o /dev/null -w '%{http_code}' http://localhost/").strip()
        assert code in ("200", "302"), f"unexpected status {code}"

    with subtest("database and staging files are not served over http"):
        for path in ["/db/wallos.db", "/db/setup_token.db", "/.tmp/probe.php"]:
            code = machine.succeed(
                f"curl -sS -o /dev/null -w '%{{http_code}}' http://localhost{path}"
            ).strip()
            assert code == "403", f"{path} answered {code}"

    with subtest("api endpoints reach php and refuse anonymous callers"):
        for path in [
            "/api/ai/get_ai.php",
            "/api/ai/generate_recommendations.php",
            "/api/admin/run_job.php",
        ]:
            response = machine.succeed(f"curl -sS -X POST http://localhost{path}")
            assert '"success":false' in response, f"{path} answered {response}"

    with subtest("first user registers on an empty database"):
        location = machine.succeed(
            "curl -sS -o /dev/null -w '%{redirect_url}' -X POST http://localhost/registration.php "
            "-d username=admin -d firstname=Ada -d lastname=Lovelace "
            "-d email=admin@example.com -d password=tortoise-hare-1 "
            "-d confirm_password=tortoise-hare-1 -d main_currency=EUR -d language=en"
        ).strip()
        assert "registered=true" in location, f"registration answered {location}"

    with subtest("uploaded logos are served over http"):
        machine.succeed("echo probe > /var/lib/wallos/logos/probe.txt")
        machine.succeed("curl -sf http://localhost/images/uploads/logos/probe.txt | grep -q probe")

    with subtest("the administrator backs up and the pool stages a restore"):
        api_key = json.loads(
            machine.succeed(
                "curl -sS -X POST http://localhost/api/users/login.php"
                " -d username=admin -d password=tortoise-hare-1"
            )
        )["api_key"]
        machine.succeed(
            f"curl -sf -o /tmp/backup.zip -X POST -H 'X-API-Key: {api_key}'"
            " -F current_password=tortoise-hare-1 http://localhost/api/admin/backup.php"
        )
        assert machine.succeed("head -c 2 /tmp/backup.zip").strip() == "PK"
        machine.succeed("echo not a zip > /tmp/junk.zip")
        response = machine.succeed(
            f"curl -sS -X POST -H 'X-API-Key: {api_key}' -F current_password=tortoise-hare-1"
            " -F file=@/tmp/junk.zip http://localhost/api/admin/restore.php"
        )
        assert "extract" in response, response
        machine.succeed("test -e /var/lib/wallos/tmp/restore.zip")

    with subtest("login page serves the installed app"):
        response = machine.succeed("curl -sS -L http://localhost/login.php")
        assert "Wallos" in response
  '';
}
