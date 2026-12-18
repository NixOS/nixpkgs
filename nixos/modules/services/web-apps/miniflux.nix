{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkEnableOption
    mkPackageOption
    mkOption
    types
    literalExpression
    mkIf
    ;
  cfg = config.services.miniflux;

  boolToInt = b: if b then 1 else 0;

  hasAdminUsername =
    (cfg.config.ADMIN_USERNAME or null) != null
    || (cfg.config.ADMIN_USERNAME_FILE or null) != null
    || cfg.credentials ? ADMIN_USERNAME;
  hasAdminPassword =
    (cfg.config.ADMIN_PASSWORD or null) != null
    || (cfg.config.ADMIN_PASSWORD_FILE or null) != null
    || cfg.credentials ? ADMIN_PASSWORD;
in

{
  options = {
    services.miniflux = {
      enable = mkEnableOption "miniflux";

      package = mkPackageOption pkgs "miniflux" { };

      createDatabaseLocally = mkOption {
        type = types.bool;
        default = true;
        description = ''
          Whether a PostgreSQL database should be automatically created and
          configured on the local host. If set to `false`, you need provision a
          database yourself.
        '';
      };

      config = mkOption {
        type = types.submodule {
          freeformType =
            with types;
            attrsOf (oneOf [
              str
              int
            ]);
          options = {
            LISTEN_ADDR = mkOption {
              type = types.str;
              default = "localhost:8080";
              description = ''
                Address to listen on. Use absolute path for a Unix socket.
                Multiple addresses can be specified, separated by commas.
              '';
              example = "127.0.0.1:8080, 127.0.0.1:8081";
            };
            DATABASE_URL = mkOption {
              type = types.nullOr types.str;
              defaultText = literalExpression ''
                if createDatabaseLocally then "user=miniflux host=/run/postgresql dbname=miniflux" else null
              '';
              default =
                if cfg.createDatabaseLocally then "user=miniflux host=/run/postgresql dbname=miniflux" else null;

              description = ''
                Postgresql connection parameters.
                See [lib/pq](https://pkg.go.dev/github.com/lib/pq#hdr-Connection_String_Parameters) for more details.
              '';
            };
            RUN_MIGRATIONS = mkOption {
              type = with types; coercedTo bool boolToInt int;
              default = true;
              description = "Run database migrations.";
            };
            CREATE_ADMIN = mkOption {
              type = with types; coercedTo bool boolToInt int;
              default = true;
              description = "Create an admin user from environment variables.";
            };
            WATCHDOG = mkOption {
              type = with types; coercedTo bool boolToInt int;
              default = true;
              description = "Enable or disable Systemd watchdog.";
            };
          };
        };
        default = { };
        description = ''
          Configuration for Miniflux, refer to
          <https://miniflux.app/docs/configuration.html>
          for documentation on the supported values.
        '';
      };

      adminCredentialsFile = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = ''
          File containing the ADMIN_USERNAME and
          ADMIN_PASSWORD (length >= 6) in the format of
          an EnvironmentFile=, as described by {manpage}`systemd.exec(5)`.
        '';
        example = "/etc/nixos/miniflux-admin-credentials";
      };

      credentials = mkOption {
        type = types.attrsOf types.path;
        default = { };
        example = {
          ADMIN_PASSWORD = "/run/secrets/miniflux/admin-password";
          OAUTH2_CLIENT_SECRET = "/run/secrets/miniflux/oauth2-client-secret";
        };
        description = ''
          Credentials loaded via systemd `LoadCredential=` and exposed to Miniflux
          as `<NAME>_FILE` environment variables under `/run/credentials/miniflux.service/`,
          which is readable under the service's AppArmor profile.

          Accepts an attribute set mapping the Miniflux configuration variable name
          (without the `_FILE` suffix) to the secret file path on disk.
          See <https://miniflux.app/docs/configuration.html> for supported `*_FILE` variables.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion =
          cfg.config.CREATE_ADMIN == 0
          || cfg.adminCredentialsFile != null
          || (hasAdminUsername && hasAdminPassword);
        message = "services.miniflux.adminCredentialsFile, or ADMIN_USERNAME(_FILE) and ADMIN_PASSWORD(_FILE) via services.miniflux.config or services.miniflux.credentials, must be set if services.miniflux.config.CREATE_ADMIN is 1";
      }
    ];

    services.postgresql = lib.mkIf cfg.createDatabaseLocally {
      enable = true;
      ensureUsers = [
        {
          name = "miniflux";
          ensureDBOwnership = true;
        }
      ];
      ensureDatabases = [ "miniflux" ];
    };

    systemd.services.miniflux-dbsetup = lib.mkIf cfg.createDatabaseLocally {
      description = "Miniflux database setup";
      requires = [ "postgresql.target" ];
      after = [
        "network.target"
        "postgresql.target"
      ];
      serviceConfig = {
        Type = "oneshot";
        User = config.services.postgresql.superUser;
        # The hstore extension is no longer needed as of v2.2.14
        # and would prevent Miniflux from starting.
        ExecStart = ''${config.services.postgresql.package}/bin/psql "miniflux" -c "DROP EXTENSION IF EXISTS hstore"'';
      };
    };

    systemd.services.miniflux = {
      description = "Miniflux service";
      wantedBy = [ "multi-user.target" ];
      requires = lib.optionals cfg.createDatabaseLocally [
        "miniflux-dbsetup.service"
        "postgresql.target"
      ];
      after = [
        "network.target"
      ]
      ++ lib.optionals cfg.createDatabaseLocally [
        "postgresql.target"
        "miniflux-dbsetup.service"
      ];

      serviceConfig = {
        Type = "notify";
        ExecStart = lib.getExe cfg.package;
        User = "miniflux";
        DynamicUser = true;
        RuntimeDirectory = "miniflux";
        RuntimeDirectoryMode = "0750";
        EnvironmentFile = lib.mkIf (cfg.adminCredentialsFile != null) cfg.adminCredentialsFile;
        LoadCredential = lib.mkIf (cfg.credentials != { }) (
          lib.mapAttrsToList (name: path: "${name}:${path}") cfg.credentials
        );
        WatchdogSec = 60;
        WatchdogSignal = "SIGKILL";
        Restart = "always";
        RestartSec = 5;

        # Hardening
        CapabilityBoundingSet = [ "" ];
        DeviceAllow = [ "" ];
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        PrivateDevices = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
        UMask = "0077";
      };

      environment =
        lib.mapAttrs (_: toString) (lib.filterAttrs (_: v: v != null) cfg.config)
        // lib.mapAttrs' (
          name: _: lib.nameValuePair "${name}_FILE" "/run/credentials/miniflux.service/${name}"
        ) cfg.credentials;
    };
    environment.systemPackages = [ cfg.package ];

    security.apparmor.policies."bin.miniflux".profile = ''
      abi <abi/4.0>,
      include <tunables/global>

      # Flag `attach_disconnected` is necessary
      # because the PostgreSQL socket path appears
      # as a "disconnected" path: `run/postgresql/.s.PGSQL.XXXX`,
      # without the trailing slash, which AppArmor can't resolve.
      # The flag prepends a `/`, which isn't recommended,
      # but there aren't any alternative currently.
      profile ${cfg.package}/bin/miniflux flags=(attach_disconnected) {
        include <abstractions/base>
        include <abstractions/nameservice>
        include <abstractions/ssl_certs>
        include <abstractions/golang>
        include "${pkgs.apparmorRulesFromClosure { name = "miniflux"; } cfg.package}"
        ${cfg.package}/bin/miniflux r,
        /run/miniflux/** rw,
        /run/postgresql/.s.PGSQL.* rw,
        /run/credentials/** r,
        include if exists <local/bin.miniflux>
      }
    '';
  };
}
