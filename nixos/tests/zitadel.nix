{ lib, pkgs, ... }:

{
  name = "zitadel";
  meta.maintainers = with lib.maintainers; [ fraggerfox ];

  nodes.machine = {
    services.postgresql = {
      enable = true;
      ensureDatabases = [ "zitadel" ];
      ensureUsers = [
        {
          name = "zitadel";
          ensureDBOwnership = true;
          ensureClauses = {
            createdb = true;
            createrole = true;
          };
        }
      ];
    };

    services.zitadel = {
      enable = true;
      masterKeyFile = pkgs.writeText "zitadel-master-key" "MasterkeyNeedsToHave32Characters";
      tlsMode = "disabled";
      settings = {
        ExternalDomain = "localhost";
        ExternalPort = 8080;
        ExternalSecure = false;
        Database.postgres = {
          Host = "/run/postgresql";
          Port = 5432;
          Database = "zitadel";
          User = {
            Username = "zitadel";
            Password = "";
            SSL.Mode = "disable";
          };
          Admin = {
            ExistingDatabase = "zitadel";
            Username = "zitadel";
            Password = "";
            SSL.Mode = "disable";
          };
        };
      };
      login.enable = true;
    };

    systemd.services.zitadel = {
      after = [ "postgresql.target" ];
      requires = [ "postgresql.target" ];
    };

    # The setup of a new instance and the login application together need
    # more than the default.
    virtualisation.memorySize = 2048;
  };

  testScript = ''
    import json

    machine.wait_for_unit("postgresql.target")
    machine.wait_for_unit("zitadel.service")
    machine.wait_for_open_port(8080)
    machine.wait_until_succeeds("curl -sf http://localhost:8080/debug/healthz", timeout=300)

    with subtest("OIDC discovery names the configured issuer"):
        discovery = json.loads(
            machine.succeed("curl -sf http://localhost:8080/.well-known/openid-configuration")
        )
        assert discovery["issuer"] == "http://localhost:8080", discovery["issuer"]

    with subtest("the console is served"):
        environment = json.loads(
            machine.succeed("curl -sf http://localhost:8080/ui/console/assets/environment.json")
        )
        assert environment["issuer"] == "http://localhost:8080", environment

    with subtest("the login application reaches the API with its token"):
        machine.wait_for_unit("zitadel-login.service")
        machine.wait_for_open_port(3000)
        machine.succeed("curl -sf http://localhost:3000/ui/v2/login/healthy")
        # "ready" answers 200 only once the application has talked to the API.
        machine.wait_until_succeeds("curl -sf http://localhost:3000/ui/v2/login/ready", timeout=120)
        machine.succeed("curl -sf http://localhost:3000/ui/v2/login/loginname")

    with subtest("a new instance sends logins to Login V2"):
        location = machine.succeed(
            "curl -s -o /dev/null -w '%{redirect_url}' --get http://localhost:8080/oauth/v2/authorize"
            f" --data-urlencode client_id={environment['clientid']}"
            " --data-urlencode redirect_uri=http://localhost:8080/ui/console/auth/callback"
            " --data-urlencode response_type=code"
            " --data-urlencode scope=openid"
            " --data-urlencode code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"
            " --data-urlencode code_challenge_method=S256"
        )
        assert "/ui/v2/login/login?authRequest=" in location, location
  '';
}
