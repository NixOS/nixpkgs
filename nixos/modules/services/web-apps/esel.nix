{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.esel;
  defaultUser = "esel";
  defaultGroup = "esel";

  env = {
    NODE_ENV = "production";
    HOST = cfg.host;
    PORT = toString cfg.port;
    BASE_URL = cfg.baseUrl;
    KEYCLOAK_URL = cfg.keycloakUrl;
  }
  // lib.optionalAttrs (cfg.database.url != null) {
    DATABASE_URL = cfg.database.url;
  }
  // cfg.environment;

  environmentValues = lib.mapAttrs (
    _: value:
    if lib.isBool value then
      lib.boolToString value
    else if lib.isList value then
      lib.concatStringsSep " " (map toString value)
    else
      toString value
  ) env;
in
{
  meta.maintainers = with lib.maintainers; [ onny ];

  options.services.esel = {
    enable = lib.mkEnableOption "esel bike-sharing platform";

    package = lib.mkPackageOption pkgs "esel" { };

    user = lib.mkOption {
      type = lib.types.str;
      default = defaultUser;
      description = "User account under which esel runs.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = defaultGroup;
      description = "Group under which esel runs.";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/var/lib/esel";
      description = "Directory for runtime state such as sessions.";
    };

    host = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Address the esel server listens on.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 3000;
      description = "TCP port the esel server listens on.";
    };

    baseUrl = lib.mkOption {
      type = lib.types.str;
      default = "http://localhost:${toString cfg.port}/";
      defaultText = lib.literalExpression ''"http://localhost:''${config.services.esel.port}/"'';
      description = "Public base URL of the esel instance, including a trailing slash.";
    };

    keycloakUrl = lib.mkOption {
      type = lib.types.str;
      example = "https://auth.example.com";
      description = "URL of the Keycloak server used for authentication.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the configured port in the firewall.";
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.oneOf [
          lib.types.str
          lib.types.int
          lib.types.float
          lib.types.bool
          lib.types.path
          lib.types.package
        ]
      );
      default = { };
      example = lib.literalExpression ''
        {
          SESSION_SECRET = "change-me";
          KEYCLOAK_CLIENT_SECRET = "change-me";
          KEYCLOAK_SERVICE_CLIENT_SECRET = "change-me";
          ESEL_WEBHOOK_SECRET = "change-me";
          ESEL_TELEGRAM_WEBHOOK_SECRET = "change-me";
        }
      '';
      description = ''
        Extra environment variables for the esel server and migration service.
        At minimum `SESSION_SECRET`, `KEYCLOAK_CLIENT_SECRET`,
        `KEYCLOAK_SERVICE_CLIENT_SECRET`, `ESEL_WEBHOOK_SECRET` and
        `ESEL_TELEGRAM_WEBHOOK_SECRET` must be provided, either here or via
        {option}`services.esel.environmentFiles`.
      '';
    };

    environmentFiles = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      default = [ ];
      example = [ "/run/secrets/esel.env" ];
      description = "Files to load additional environment variables from.";
    };

    database = {
      createLocally = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to enable and configure a local PostgreSQL server with the
          required extensions. TimescaleDB is unfree; set
          `nixpkgs.config.allowUnfree = true` when using this option.
        '';
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = "esel";
        description = "Name of the PostgreSQL database.";
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = cfg.user;
        defaultText = lib.literalExpression "config.services.esel.user";
        description = ''
          PostgreSQL role used by esel. When creating the database locally this
          must match the system user running the service (peer authentication).
          The role is created as a superuser because migrations install
          extensions and configure TimescaleDB policies.
        '';
      };

      url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default =
          if cfg.database.createLocally then
            "postgresql://${cfg.database.user}@localhost/${cfg.database.name}?host=/run/postgresql"
          else
            null;
        defaultText = lib.literalExpression ''
          "postgresql://''${config.services.esel.database.user}@localhost/''${config.services.esel.database.name}?host=/run/postgresql"
        '';
        description = ''
          PostgreSQL connection URL. Required when
          {option}`services.esel.database.createLocally` is false.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.database.createLocally || cfg.database.url != null;
        message = "services.esel.database.url must be set when services.esel.database.createLocally is false.";
      }
      {
        assertion = !cfg.database.createLocally || cfg.database.user == cfg.user;
        message = "services.esel.database.user must match services.esel.user when using a local database.";
      }
      {
        assertion = lib.hasSuffix "/" cfg.baseUrl;
        message = "services.esel.baseUrl must end with a trailing slash.";
      }
    ];

    users.users = lib.optionalAttrs (cfg.user == defaultUser) {
      "${defaultUser}" = {
        isSystemUser = true;
        group = cfg.group;
        description = "esel service user";
      };
    };

    users.groups = lib.optionalAttrs (cfg.group == defaultGroup) {
      "${defaultGroup}" = { };
    };

    systemd.tmpfiles.settings."10-esel" = {
      "${cfg.dataDir}"."d" = {
        mode = "0700";
        inherit (cfg) user group;
      };

      # The server resolves its static assets relative to its working directory,
      # which has to be writable for the file-backed session storage.
      "${cfg.dataDir}/build"."L+" = {
        argument = "${cfg.package}/lib/esel/build";
      };

      "${cfg.dataDir}/public"."L+" = {
        argument = "${cfg.package}/lib/esel/public";
      };
    };

    systemd.services.esel-migrate = {
      description = "esel database migrations";
      after = lib.optional cfg.database.createLocally "postgresql.target";
      wants = lib.optional cfg.database.createLocally "postgresql.target";
      requires = lib.optional cfg.database.createLocally "postgresql.target";
      environment = environmentValues;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = cfg.user;
        Group = cfg.group;
        EnvironmentFile = cfg.environmentFiles;
        ExecStart = lib.getExe' cfg.package "esel-migrate";

        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectSystem = "strict";
        ProtectProc = "invisible";
        ProcSubset = "pid";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
    };

    systemd.services.esel = {
      description = "esel bike-sharing platform";
      wantedBy = [ "multi-user.target" ];
      after = [
        "network-online.target"
        "esel-migrate.service"
      ]
      ++ lib.optional cfg.database.createLocally "postgresql.target";
      wants = [ "network-online.target" ] ++ lib.optional cfg.database.createLocally "postgresql.target";
      requires = [
        "esel-migrate.service"
      ]
      ++ lib.optional cfg.database.createLocally "postgresql.target";
      environment = environmentValues;
      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.dataDir;
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = cfg.environmentFiles;
        Restart = "on-failure";
        ReadWritePaths = [ cfg.dataDir ];

        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectSystem = "strict";
        ProtectProc = "invisible";
        ProcSubset = "pid";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
    };

    services.postgresql = lib.mkIf cfg.database.createLocally {
      enable = true;
      extensions =
        ps: with ps; [
          postgis
          timescaledb
        ];
      settings.shared_preload_libraries = lib.mkDefault "timescaledb";
      ensureDatabases = [ cfg.database.name ];
      ensureUsers = [
        {
          name = cfg.database.user;
          ensureClauses.superuser = true;
        }
      ];
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.port ];
    };
  };
}
