{ lib, ... }:
{
  name = "opentodo";
  meta.maintainers = with lib.maintainers; [ shrub24 ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.opentodo = {
        enable = true;
        settings = {
          OPENTODO_BASE_URL = "http://127.0.0.1:8080";
          OPENTODO_BACKUP_DESTINATION = "local";
        };
      };
      environment.systemPackages = [
        pkgs.jq
        pkgs.opentodo.websign
      ];
    };

  testScript = ''
    import json

    url = "http://127.0.0.1:8080"
    api = f"curl --fail --silent --show-error -b /tmp/cookies -c /tmp/cookies -H 'Content-Type: application/json' {url}/api/v1"
    owner = json.dumps({"email": "owner@example.com", "name": "Owner", "password": "correct horse battery staple"})

    def service(prop):
      return machine.succeed(f"systemctl show --property={prop} --value opentodo.service").strip()

    machine.wait_for_unit("opentodo.service")
    machine.wait_until_succeeds(f"curl --fail --silent {url}/healthz")

    with subtest("serves the web app the release signed"):
      machine.succeed(f"websign verify -require-signed {url}/")

    with subtest("a restore from the web app restarts the server in place"):
      machine.succeed(f"{api}/auth/register -d '{owner}'")
      machine.succeed(f"{api}/backups/run -X POST")
      archive = machine.wait_until_succeeds(f"{api}/backups/archives | jq --exit-status --raw-output '.archives[0].name'").strip()
      prepare = json.dumps({"source": {"archive": archive}})
      staged = machine.succeed(f"{api}/backups/restore/prepare -d '{prepare}' | jq --raw-output .id").strip()
      confirm = json.dumps({"id": staged, "confirm": "RESTORE"})
      pid = service("MainPID")
      machine.succeed(f"{api}/backups/restore -d '{confirm}' | jq --exit-status '.status == \"restarting\"'")
      machine.wait_until_succeeds(f"{api}/auth/login -d '{owner}'")
      machine.succeed(f"{api}/backups/restore | jq --exit-status .last.ok")
      assert service("MainPID") == pid, "the server did not re-execute in place"
      assert service("NRestarts") == "0", "systemd restarted the server"

    with subtest("admin commands run against the service's data and base URL"):
      link = machine.succeed("opentodo-manage reset-owner-password")
      assert f"{url}/" in link, link
  '';
}
