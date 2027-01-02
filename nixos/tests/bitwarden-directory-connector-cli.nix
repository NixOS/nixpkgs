{ pkgs, ... }:
let
  ldapSuffix = "dc=example,dc=org";
  ldapUser = "cn=admin,${ldapSuffix}";
  ldapPassword = "ldap-password";
  userPassword = "user-password";
  vaultwardenPort = 8000;
  vaultwardenUrl = "http://server:${toString vaultwardenPort}";
in
{
  name = "bitwarden-directory-connector-cli";
  meta = {
    inherit (pkgs.bitwarden-directory-connector-cli.meta) maintainers;
  };

  nodes.server =
    { pkgs, ... }:
    {
      services.openldap = {
        enable = true;
        settings.children = {
          "cn=schema".includes = [
            "${pkgs.openldap}/etc/schema/core.ldif"
            "${pkgs.openldap}/etc/schema/cosine.ldif"
            "${pkgs.openldap}/etc/schema/inetorgperson.ldif"
          ];
          "olcDatabase={1}mdb".attrs = {
            objectClass = [
              "olcDatabaseConfig"
              "olcMdbConfig"
            ];
            olcDatabase = "{1}mdb";
            olcDbDirectory = "/var/lib/openldap/db";
            olcSuffix = ldapSuffix;
            olcRootDN = ldapUser;
            olcRootPW = ldapPassword;
          };
        };
        declarativeContents.${ldapSuffix} = ''
          dn: ${ldapSuffix}
          objectClass: domain
          dc: example

          dn: ou=users,${ldapSuffix}
          objectClass: organizationalUnit
          ou: users

          dn: ou=groups,${ldapSuffix}
          objectClass: organizationalUnit
          ou: groups

          dn: cn=snoopy,ou=users,${ldapSuffix}
          objectClass: inetOrgPerson
          cn: snoopy
          sn: snoopy
          mail: snoopy@example.org

          dn: cn=woodstock,ou=users,${ldapSuffix}
          objectClass: inetOrgPerson
          cn: woodstock
          sn: woodstock
          mail: woodstock@example.org

          dn: cn=beagles,ou=groups,${ldapSuffix}
          objectClass: groupOfNames
          cn: beagles
          member: cn=snoopy,ou=users,${ldapSuffix}
        '';
      };

      services.vaultwarden = {
        enable = true;
        config = {
          ROCKET_ADDRESS = "::";
          ROCKET_PORT = vaultwardenPort;
          ORG_GROUPS_ENABLED = true;
        };
      };

      services.bitwarden-directory-connector-cli = {
        enable = true;
        domain = vaultwardenUrl;
        ldap = {
          hostname = "server";
          rootPath = ldapSuffix;
          username = ldapUser;
        };
        secrets.ldap = "${pkgs.writeText "ldap-password" ldapPassword}";
        organizations = {
          peanuts = {
            sync = {
              users = true;
              groups = true;
              memberAttribute = "member";
              revisionDateAttribute = "modifyTimestamp"; # Simulate AD
            };
            secrets = {
              client_path_id = "/run/peanuts-id";
              client_path_secret = "/run/peanuts-secret";
            };
          };
          doghouse = {
            sync = {
              users = true;
              userFilter = "(cn=snoopy)";
            };
            secrets = {
              client_path_id = "/run/doghouse-id";
              client_path_secret = "/run/doghouse-secret";
            };
          };
        };
      };

      specialisation.filtered.configuration = {
        services.bitwarden-directory-connector-cli.organizations.peanuts.sync.userFilter = "(cn=snoopy)";
      };

      networking.firewall.allowedTCPPorts = [
        389
        vaultwardenPort
      ];
    };

  nodes.client =
    { pkgs, ... }:
    {
      services.oo7.enable = true;

      users.users.charlie = {
        isNormalUser = true;
        password = userPassword;
      };

      environment.systemPackages = [
        pkgs.bitwarden-directory-connector-cli
        pkgs.jq
      ];
    };

  testScript =
    { nodes, ... }:
    let
      cfg = nodes.server.services.bitwarden-directory-connector-cli;
      settings = pkgs.writeText "settings.json" (
        builtins.toJSON {
          directoryLdap = builtins.fromJSON cfg.ldap.finalJSON;
          sync = builtins.fromJSON cfg.organizations.peanuts.sync.finalJSON;
        }
      );
    in
    ''
      import json
      import shlex
      from typing import Any


      def request(path: str, *args: str, data: Any = None, token: str = "") -> Any:
          command = ["curl", "-sSf", "${vaultwardenUrl}" + path, *args]
          if data is not None:
              command += ["--json", json.dumps(data)]
          if token:
              command += ["-H", f"Authorization: Bearer {token}"]
          return json.loads(server.succeed(shlex.join(command)))


      def sync(name: str) -> str:
          unit = f"bitwarden-directory-connector-cli-{name}.service"
          server.succeed(f"systemctl start {unit}", "journalctl --sync")
          return server.succeed(f"journalctl --invocation=0 -u {unit}")


      start_all()
      server.wait_for_unit("openldap.service")
      server.wait_for_unit("vaultwarden.service")
      server.wait_for_open_port(${toString vaultwardenPort})

      owner = "charlie@example.org"

      # Sign up and log in
      verification_token = request(
          "/identity/accounts/register/send-verification-email",
          data={"email": owner, "name": "Charlie Brown"},
      )
      request(
          "/identity/accounts/register/finish",
          data={
              "email": owner,
              "emailVerificationToken": verification_token,
              "kdf": 0,
              "kdfIterations": 600000,
              "masterPasswordHash": "hash",
              "userSymmetricKey": "key",
              "userAsymmetricKeys": {
                  "publicKey": "key",
                  "encryptedPrivateKey": "key",
              },
          },
      )
      token = request(
          "/identity/connect/token",
          "-H", "Bitwarden-Client-Version: ${pkgs.vaultwarden.webvault.version}",
          "-d", "grant_type=password",
          "-d", f"username={owner}",
          "-d", "password=hash",
          "-d", "scope=api offline_access",
          "-d", "client_id=web",
          "-d", "deviceType=9",
          "-d", "deviceIdentifier=00000000-0000-0000-0000-000000000000",
          "-d", "deviceName=test",
      )["access_token"]


      # Create an organization and an API key for the connector to log in with
      def create_organization(name: str) -> tuple[str, str]:
          organization = request(
              "/api/organizations",
              data={
                  "name": name,
                  "billingEmail": owner,
                  "collectionName": "collection",
                  "key": "key",
                  "planType": 0,
              },
              token=token,
          )["id"]
          secret = request(
              f"/api/organizations/{organization}/api-key",
              data={"masterPasswordHash": "hash"},
              token=token,
          )["apiKey"]
          server.succeed(
              f"echo organization.{organization} > /run/{name}-id",
              f"echo {secret} > /run/{name}-secret",
          )
          return organization, secret


      def members(organization: str) -> dict[str, list[str]]:
          group_names = {
              group["id"]: group["name"]
              for group in request(f"/api/organizations/{organization}/groups", token=token)["data"]
          }
          return {
              member["email"]: [group_names[group_id] for group_id in member["groups"]]
              for member in request(
                  f"/api/organizations/{organization}/users?includeGroups=true", token=token
              )["data"]
          }


      peanuts, secret = create_organization("peanuts")
      doghouse, _ = create_organization("doghouse")

      with subtest("Sync users and groups from OpenLDAP to Vaultwarden"):
          sync("peanuts")
          t.assertEqual(
              members(peanuts),
              {owner: [], "snoopy@example.org": ["beagles"], "woodstock@example.org": []},
          )

      with subtest("Sync organizations separately"):
          sync("doghouse")
          t.assertEqual(members(doghouse), {owner: [], "snoopy@example.org": []})

      with subtest("Sync as a user with secrets in the keyring"):
          client.wait_until_tty_matches("1", "login: ")
          client.send_chars("charlie\n")
          client.wait_until_tty_matches("1", "Password: ")
          client.send_chars("${userPassword}\n")
          client.wait_until_succeeds("pgrep -u charlie bash")
          client.wait_for_unit("oo7-daemon.service", "charlie")

          def connector(*args: str) -> str:
              command = shlex.join(["bitwarden-directory-connector-cli", *args])
              return client.succeed(f"su - charlie -c {shlex.quote(command)}")

          connector("config", "server", "${vaultwardenUrl}")
          connector("login", f"organization.{peanuts}", secret)

          data_file = shlex.quote(connector("data-file").strip())
          client.succeed(
              f"jq -s add {data_file} ${settings} > /tmp/data.json",
              f"cat /tmp/data.json > {data_file}",
          )
          connector("config", "directory", "0")
          connector("config", "ldap.password", "${ldapPassword}")
          t.assertIn("Synced 1 group(s) and 2 user(s).", connector("sync"))

          data = client.succeed(f"cat {data_file}")
          t.assertNotIn(secret, data)
          t.assertNotIn("${ldapPassword}", data)

      # Catch upstream changes to the config schema used in the module
      with subtest("Keep state between runs"):
          t.assertIn("Synced 0 group(s) and 0 user(s).", sync("peanuts"))

      with subtest("Sync unchanged users that match a new filter"):
          server.succeed("/run/current-system/specialisation/filtered/bin/switch-to-configuration test")
          t.assertIn("Synced 1 group(s) and 1 user(s).", sync("peanuts"))
          server.succeed("/run/booted-system/bin/switch-to-configuration test")
          t.assertIn("Synced 1 group(s) and 2 user(s).", sync("peanuts"))
    '';
}
