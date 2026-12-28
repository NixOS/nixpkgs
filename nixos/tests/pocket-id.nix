{ pkgs, lib, ... }:

let
  # !!! Don't do this with real keys. The /nix store is world-readable!
  ENCRYPTION_KEY = pkgs.writeText "pocket-id-encryption-key" "SUeAyRRFZ1uf03ClOE+o++BVENSE/Ptb9YFRF2Sk+zM=";
in
{
  name = "pocket-id";
  meta.maintainers = with lib.maintainers; [
    gepbird
    ymstnt
  ];

  nodes = {
    machineSqlite =
      { ... }:
      {
        services.pocket-id = {
          enable = true;
          settings = {
            PORT = 10001;
            ENABLED_FEATURES = [ "cimd" ];
            APPEARANCE = {
              signInLayout = "card";
            };
          };
          credentials = {
            inherit ENCRYPTION_KEY;
          };
        };
      };

    machinePostgres =
      { config, ... }:
      let
        username = config.services.pocket-id.user;
      in
      {
        services.pocket-id = {
          enable = true;
          settings = {
            PORT = 10001;
            DB_CONNECTION_STRING = "postgresql:///${username}?host=/run/postgresql";
          };
          credentials = {
            inherit ENCRYPTION_KEY;
          };
        };

        systemd.services.pocket-id = {
          after = [ "postgresql.target" ];
          requires = [ "postgresql.target" ];
        };

        services.postgresql = {
          enable = true;
          ensureUsers = [
            {
              name = "${username}";
              ensureDBOwnership = true;
            }
          ];
          ensureDatabases = [ "${username}" ];
        };
      };
  };

  testScript =
    { nodes, ... }:
    let
      settingsSqlite = nodes.machineSqlite.services.pocket-id.settings;
      settingsPostgres = nodes.machinePostgres.services.pocket-id.settings;
      inherit (builtins) toString;
    in
    ''
      machineSqlite.wait_for_unit("pocket-id.service")
      machineSqlite.wait_until_succeeds("curl -sf http://localhost:${toString settingsSqlite.PORT}/healthz")

      backend_status = machineSqlite.succeed("curl -L -o /tmp/backend-output -w '%{http_code}' http://localhost:${toString settingsSqlite.PORT}/api/users/me")
      assert backend_status == "401"
      machineSqlite.succeed("grep 'You are not signed in' /tmp/backend-output")

      frontend_status = machineSqlite.succeed("curl -L -o /tmp/frontend-output -w '%{http_code}' http://localhost:${toString settingsSqlite.PORT}")
      assert frontend_status == "200"


      machinePostgres.wait_for_unit("pocket-id.service")
      machinePostgres.wait_until_succeeds("curl -sf http://localhost:${toString settingsPostgres.PORT}/healthz")

      backend_status = machinePostgres.succeed("curl -L -o /tmp/backend-output -w '%{http_code}' http://localhost:${toString settingsPostgres.PORT}/api/users/me")
      assert backend_status == "401"
      machinePostgres.succeed("grep 'You are not signed in' /tmp/backend-output")

      frontend_status = machinePostgres.succeed("curl -L -o /tmp/frontend-output -w '%{http_code}' http://localhost:${toString settingsPostgres.PORT}")
      assert frontend_status == "200"
    '';
}
