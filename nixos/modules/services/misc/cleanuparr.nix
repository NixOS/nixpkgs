{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.services.cleanuparr;
  isPg = cfg.settings.DATABASE_PROVIDER == "postgres";
  pgLocal = isPg && cfg.database.createLocally;
  pgSocket =
    isPg && cfg.settings.POSTGRES_HOST != null && lib.hasPrefix "/" cfg.settings.POSTGRES_HOST;
  pgPeerAuth = pgSocket && cfg.database.passwordFile == null;

  # Mirrors Cleanuparr.Shared.Helpers.BasePathValidator: must start with '/', contain no dots or double slashes, no trailing slash, and only letters/numbers/hyphens/underscores per path segment.
  basePathValid = p: builtins.match "/[a-zA-Z0-9_-]+(/[a-zA-Z0-9_-]+)*" p != null;

  defaultConfigPath = "/var/lib/cleanuparr";
  defaultLogsPath = "/var/log/cleanuparr";
in
{
  options.services.cleanuparr = {
    enable = lib.mkEnableOption "Cleanuparr, an advanced download queue cleaner for the *arr ecosystem";

    package = lib.mkPackageOption pkgs "cleanuparr" { };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the firewall for the configured port.";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = "cleanuparr";
      description = "User account under which Cleanuparr runs.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "cleanuparr";
      description = "Group under which Cleanuparr runs.";
    };

    database = {
      createLocally = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to provision a local PostgreSQL database and role when
          {option}`services.cleanuparr.settings.DATABASE_PROVIDER` is `postgres`.
        '';
      };

      passwordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = "/run/secrets/cleanuparr-postgres";
        description = ''
          File containing the password for a PostgreSQL instance that the
          module does not provision. The service receives its contents as
          `POSTGRES_PASS`. Leave this option unset to use peer authentication
          over a Unix socket.
        '';
      };
    };

    settings = lib.mkOption {
      default = { };
      example = lib.literalExpression ''
        {
          BIND_ADDRESS = "127.0.0.1";
          BASE_PATH = "/cleanuparr";
          TZ = "Australia/Melbourne";
        }
      '';
      description = ''
        Environment variables passed to Cleanuparr. Variables set to `null`
        are omitted. See the [Cleanuparr repository](https://github.com/Cleanuparr/Cleanuparr)
        for the supported variables.

        NixOS stores these values in the world-readable Nix store. Put secrets
        in {option}`services.cleanuparr.environmentFile` instead.
      '';
      type = lib.types.submodule {
        freeformType =
          with lib.types;
          attrsOf (
            nullOr (oneOf [
              str
              int
            ])
          );

        options = {
          CLEANUPARR_CONFIG_PATH = lib.mkOption {
            type = lib.types.str;
            default = defaultConfigPath;
            description = ''
              Directory for Cleanuparr's configuration, SQLite database and
              Data Protection keyring. Systemd creates the default directory
              through `StateDirectory`; create and own any other directory
              yourself.
            '';
          };

          CLEANUPARR_LOGS_PATH = lib.mkOption {
            type = lib.types.str;
            default = defaultLogsPath;
            description = ''
              Directory for Cleanuparr's log files. Systemd creates the default
              directory through `LogsDirectory`; create and own any other
              directory yourself.
            '';
          };

          PORT = lib.mkOption {
            type = lib.types.port;
            default = 11011;
            description = "TCP port used by Cleanuparr's web UI and API.";
          };

          BIND_ADDRESS = lib.mkOption {
            type = lib.types.str;
            default = "0.0.0.0";
            example = "127.0.0.1";
            description = "IP address or wildcard address on which Cleanuparr listens.";
          };

          BASE_PATH = lib.mkOption {
            type = lib.types.nullOr (lib.types.addCheck lib.types.str basePathValid);
            default = null;
            example = "/cleanuparr";
            description = "URL path prefix under which Cleanuparr is served.";
          };

          DATABASE_PROVIDER = lib.mkOption {
            type = lib.types.enum [
              "sqlite"
              "postgres"
            ];
            default = "sqlite";
            description = "Database backend used by Cleanuparr.";
          };

          POSTGRES_HOST = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = if pgLocal then "/run/postgresql" else null;
            defaultText = lib.literalExpression ''
              if settings.DATABASE_PROVIDER == "postgres" && database.createLocally
              then "/run/postgresql"
              else null
            '';
            example = "db.example.com";
            description = ''
              PostgreSQL host. A value starting with `/` is a Unix socket directory.
            '';
          };

          POSTGRES_PORT = lib.mkOption {
            type = lib.types.nullOr lib.types.port;
            default = null;
            example = 5432;
            description = "PostgreSQL port. `null` uses Npgsql's default of `5432`.";
          };

          POSTGRES_USER = lib.mkOption {
            type = lib.types.str;
            default = "cleanuparr";
            description = "PostgreSQL username.";
          };

          POSTGRES_DB = lib.mkOption {
            type = lib.types.str;
            default = "cleanuparr";
            description = "PostgreSQL database name.";
          };

          POSTGRES_EXTRA_PARAMS = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            example = "SSL Mode=Require";
            description = ''
              Additional [Npgsql connection-string parameters](https://www.npgsql.org/doc/connection-string-parameters.html),
              separated by semicolons.
            '';
          };
        };
      };
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Environment file for secrets and other runtime variables.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = isPg && !cfg.database.createLocally -> cfg.settings.POSTGRES_HOST != null;
        message = "services.cleanuparr.settings.POSTGRES_HOST must be set when DATABASE_PROVIDER is \"postgres\" and database.createLocally is false.";
      }
      {
        assertion = isPg && !cfg.database.createLocally -> pgSocket || cfg.database.passwordFile != null;
        message = "services.cleanuparr.database.passwordFile must be set when DATABASE_PROVIDER is \"postgres\", database.createLocally is false and POSTGRES_HOST is not a Unix socket directory.";
      }
      {
        assertion = pgLocal -> cfg.database.passwordFile == null;
        message = "services.cleanuparr.database.passwordFile must be unset when database.createLocally is true: peer authentication needs no password.";
      }
      {
        assertion = pgLocal -> cfg.settings.POSTGRES_USER == cfg.user;
        message = "services.cleanuparr.settings.POSTGRES_USER must match services.cleanuparr.user when database.createLocally is true, since peer authentication matches on the OS username.";
      }
    ];

    users.users = lib.mkIf (cfg.user == "cleanuparr") {
      cleanuparr = {
        isSystemUser = true;
        group = cfg.group;
        home = cfg.settings.CLEANUPARR_CONFIG_PATH;
      };
    };

    users.groups = lib.mkIf (cfg.group == "cleanuparr") {
      cleanuparr = { };
    };

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.settings.PORT ];

    services.postgresql = lib.mkIf pgLocal {
      enable = lib.mkDefault true;
      ensureDatabases = [ cfg.settings.POSTGRES_DB ];
      ensureUsers = [
        {
          name = cfg.settings.POSTGRES_USER;
          ensureDBOwnership = true;
        }
      ];
    };

    systemd.services.cleanuparr = {
      description = "Cleanuparr";
      after = [ "network.target" ] ++ lib.optional (pgLocal || pgSocket) "postgresql.target";
      requires = lib.optional pgLocal "postgresql.target";
      wantedBy = [ "multi-user.target" ];

      # User settings come last so that they take precedence.
      environment =
        lib.optionalAttrs pgPeerAuth {
          # Cleanuparr's connection-string builder requires a non-empty
          # value but never validates it. Peer auth ignores the password,
          # so this placeholder is not a secret.
          POSTGRES_PASS = "unused-peer-auth";
        }
        // lib.mapAttrs (_: toString) (lib.filterAttrs (_: v: v != null) cfg.settings);

      # Cleanuparr only reads POSTGRES_PASS from the environment, so the
      # LoadCredential'd file has to be exported at start.
      script =
        lib.optionalString (cfg.database.passwordFile != null) ''
          export POSTGRES_PASS="$(< "$CREDENTIALS_DIRECTORY/postgres-pass")"
        ''
        + ''
          exec ${lib.getExe cfg.package}
        '';

      serviceConfig = {
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.settings.CLEANUPARR_CONFIG_PATH;
        StateDirectory = "cleanuparr";
        StateDirectoryMode = "0750";
        LogsDirectory = "cleanuparr";
        LogsDirectoryMode = "0750";
        Restart = "on-failure";

        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        ReadWritePaths = [
          cfg.settings.CLEANUPARR_CONFIG_PATH
          cfg.settings.CLEANUPARR_LOGS_PATH
        ];
      }
      // lib.optionalAttrs (cfg.environmentFile != null) {
        EnvironmentFile = cfg.environmentFile;
      }
      // lib.optionalAttrs (cfg.database.passwordFile != null) {
        LoadCredential = [ "postgres-pass:${cfg.database.passwordFile}" ];
      };
    };
  };

  meta = {
    doc = ./cleanuparr.md;
    maintainers = with lib.maintainers; [ mistyttm ];
  };
}
