{ lib, pkgs, ... }:
let
  uiTag = lib.last (lib.splitString "-" pkgs.jellystat.ui.version);
in
{
  name = "jellystat";
  meta.maintainers = with lib.maintainers; [ mistyttm ];

  nodes =
    let
      common = {
        services.jellystat = {
          enable = true;
          secretFiles.JWT_KEY = pkgs.writeText "jellystat-jwt" "test-jwt-key-that-is-at-least-32-characters";
        };
        # The service is slow to start under emulation.
        virtualisation.memorySize = 2048;
      };
    in
    {
      machine = common;
      customDataDir = lib.recursiveUpdate common {
        services.jellystat.dataDir = "/srv/jellystat";
        system.stateVersion = "26.11";
      };
    };

  testScript = ''
    import json

    start_all()
    machine.wait_for_unit("jellystat.service")
    machine.wait_for_open_port(3000)

    with subtest("state directories are created"):
        machine.succeed("test -d /var/lib/jellystat/backups")

    with subtest("database is reachable over the socket"):
        info = json.loads(machine.wait_until_succeeds(
            "curl --fail -s http://localhost:3000/System/Info"
        ))
        assert info["state"] == "Unconfigured", f"unexpected state: {info}"
        assert info["uiTag"] == "${uiTag}", f"unexpected UI tag: {info}"

    with subtest("UI is served"):
        machine.succeed("curl --fail -s http://localhost:3000/ | grep -i '<html'")

    with subtest("protected API rejects unauthenticated requests"):
        machine.succeed(
            "test $(curl -s -o /dev/null -w '%{http_code}' http://localhost:3000/Api/Version) = 401"
        )

    with subtest("first user can be created and log in"):
        creds = json.dumps({"username": "admin", "password": "admin"})
        machine.succeed(
            f"curl --fail -s -H 'Content-Type: application/json' -d '{creds}' "
            "http://localhost:3000/Auth/CreateUser"
        )
        # Signing the token requires JWT_KEY from LoadCredential.
        token = json.loads(machine.succeed(
            f"curl --fail -s -H 'Content-Type: application/json' -d '{creds}' "
            "http://localhost:3000/Auth/Login"
        ))["token"]
        assert token, "login returned no token"

    with subtest("updates are never offered"):
        version = json.loads(machine.succeed(
            f"curl --fail -s -H 'Authorization: Bearer {token}' "
            "http://localhost:3000/Api/CheckForUpdates -X POST"
        ))
        assert not version["uiHasUpdate"], f"unexpected UI update: {version}"
        assert not version["apiHasUpdate"], f"unexpected API update: {version}"

    with subtest("refuses to start on a Jellystat v1 database"):
        machine.succeed(
            "runuser -u postgres -- psql -d jellystat -c 'CREATE TABLE jf_playback_activity ()'"
        )
        machine.systemctl("restart jellystat.service")
        machine.wait_until_succeeds(
            "journalctl -u jellystat.service | grep 'belongs to Jellystat v1'"
        )

    with subtest("custom dataDir and pre-27.05 database name"):
        customDataDir.wait_for_unit("jellystat.service")
        customDataDir.wait_for_open_port(3000)
        customDataDir.succeed("test \"$(stat -c %U:%G /srv/jellystat/backups)\" = jellystat:jellystat")
        customDataDir.wait_until_succeeds("curl --fail -s http://localhost:3000/System/Info")
        owner = customDataDir.succeed(
            "runuser -u postgres -- psql -tAc \"SELECT pg_get_userbyid(datdba) FROM pg_database WHERE datname = 'jellystat_v2'\""
        ).strip()
        assert owner == "jellystat", f"unexpected owner of jellystat_v2: {owner!r}"
  '';
}
