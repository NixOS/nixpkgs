import ./make-test-python.nix (
  let
    host = "127.0.0.1";
    port = 1234;
    dataDir = "/stash";
  in
  { pkgs, lib, ... }:
  {
    name = "stash";
    meta.maintainers = pkgs.stash.meta.maintainers;

    nodes =
      let
        config = {
          services.stash = {
            inherit dataDir;
            enable = true;
            mutableSettings = false;

            plugins =
              let
                src = pkgs.fetchFromGitHub {
                  owner = "stashapp";
                  repo = "CommunityScripts";
                  rev = "9b6fac4934c2fac2ef0859ea68ebee5111fc5be5";
                  hash = "sha256-PO3J15vaA7SD4r/LyHlXjnpaeYAN9Q++O94bIWdz7OA=";
                };
              in
              [
                (pkgs.runCommand "stashNotes" { inherit src; } ''
                  mkdir -p $out/plugins
                  cp -r $src/plugins/stashNotes $out/plugins/stashNotes
                '')
                (pkgs.runCommand "Theme-Plex" { inherit src; } ''
                  mkdir -p $out/plugins
                  cp -r $src/themes/Theme-Plex $out/plugins/Theme-Plex
                '')
              ];

            mutableScrapers = true;
            scrapers =
              let
                src = pkgs.fetchFromGitHub {
                  owner = "stashapp";
                  repo = "CommunityScrapers";
                  rev = "2ece82d17ddb0952c16842b0775274bcda598d81";
                  hash = "sha256-AEmnvM8Nikhue9LNF9dkbleYgabCvjKHtzFpMse4otM=";
                };
              in
              [
                (pkgs.runCommand "FTV" { inherit src; } ''
                  mkdir -p $out/scrapers/FTV
                  cp -r $src/scrapers/FTV.yml $out/scrapers/FTV
                '')
              ];

            settings = {
              inherit host port;

              stash = [ { path = "/srv"; } ];
            };
          };
        };
      in
      {
        unauthenticated = lib.recursiveUpdate config {
          services.stash.settings = {
            jwt_secret_key = null;
            session_store_key = null;
          };
        };
        authenticated = lib.recursiveUpdate config {
          services.stash = {
            username = "test";
            passwordFile = pkgs.writeText "stash-password" "MyPassword";
            jwtSecretKeyFile = pkgs.writeText "jwt_secret_key" "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
            sessionStoreKeyFile = pkgs.writeText "session_store_key" "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb";
          };
        };
      };

    testScript = ''
      import json

      machines = [ authenticated, unauthenticated ]

      start_all()

      for m in machines:
        m.wait_for_unit("stash.service")
        m.wait_for_open_port(${toString port}, "${host}")
        m.succeed("curl --fail http://${host}:${toString port}/")

      read_keys = (
        "${lib.getExe pkgs.yq-go} -e -o=json "
        "'[.jwt_secret_key, .session_store_key]' ${dataDir}/config.yml"
      )

      with subtest("Null key settings preserve generated keys across restarts"):
        keys = json.loads(unauthenticated.succeed(read_keys))
        assert all(keys)
        unauthenticated.succeed("echo 'temporary: true' >> ${dataDir}/config.yml")
        unauthenticated.succeed("systemctl restart stash.service")
        unauthenticated.wait_for_open_port(${toString port}, "${host}")
        assert json.loads(unauthenticated.succeed(read_keys)) == keys
        unauthenticated.fail("grep '^temporary:' ${dataDir}/config.yml")

      with subtest("Explicit keys allow recovery from a malformed configuration"):
        authenticated.succeed("systemctl stop stash.service")
        authenticated.succeed("echo 'invalid: [' > ${dataDir}/config.yml")
        authenticated.succeed("systemctl start stash.service")
        authenticated.wait_for_open_port(${toString port}, "${host}")
        assert json.loads(authenticated.succeed(read_keys)) == ["a" * 60, "b" * 60]

      with subtest("Test plugins/scrapers"):
        for m in machines:
          with subtest("mutable plugins directory should not exist"):
            m.fail("test -d ${dataDir}/plugins")
          with subtest("mutable scrapers directory should exist and scraper FTV should be linked"):
            m.succeed("test -L ${dataDir}/scrapers/FTV")

      with subtest("Test authentication"):
        query = (
          "curl --silent --show-error "
          "-H 'Content-Type: application/json' "
          """-d '{"query": "{findScenes { count } }"}' """
          "http://${host}:${toString port}/graphql"
        )

        response = json.loads(unauthenticated.succeed(query + " --fail"))
        assert response["data"]["findScenes"]["count"] == 0, response

        status = authenticated.succeed(
          query + " --output /dev/null --write-out '%{http_code}'"
        )
        assert status.strip() == "401", f"Expected HTTP 401, got {status}"
    '';
  }
)
