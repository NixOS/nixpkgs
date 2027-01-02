{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.spliit;

  localDatabaseUrl = "postgresql://spliit@localhost/spliit?host=/run/postgresql";

  environment = lib.mapAttrs (
    _: value: if lib.isBool value then lib.boolToString value else toString value
  ) (lib.filterAttrs (_: value: value != null) cfg.settings);

  environmentFiles = lib.optional (cfg.environmentFile != null) cfg.environmentFile;

  # IPv6 addresses have to be bracketed in URLs.
  host =
    if lib.hasInfix ":" cfg.settings.HOSTNAME then
      "[${cfg.settings.HOSTNAME}]"
    else
      cfg.settings.HOSTNAME;

  mkDatabaseUrlOption =
    description:
    lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = if cfg.database.createLocally then localDatabaseUrl else null;
      defaultText = lib.literalExpression ''
        if config.services.spliit.database.createLocally then "${localDatabaseUrl}" else null
      '';
      example = "postgresql://spliit@db.example.com/spliit";
      description = ''
        ${description}
        Use [](#opt-services.spliit.environmentFile) instead if it contains a password.
      '';
    };
in
{
  options.services.spliit = {
    enable = lib.mkEnableOption "Spliit, a web application for sharing expenses";

    package = lib.mkPackageOption pkgs "spliit" { };

    database.createLocally = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to create a local PostgreSQL database and user, both named `spliit`.
        The connection uses a unix socket and peer authentication.
      '';
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/run/secrets/spliit.env";
      description = ''
        File with environment variables in the format of {manpage}`systemd.exec(5)`, for
        secrets such as `S3_UPLOAD_SECRET`, `OPENAI_API_KEY` and `CRON_SECRET`.
        It takes precedence over [](#opt-services.spliit.settings).
      '';
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType =
          with lib.types;
          attrsOf (
            nullOr (oneOf [
              bool
              int
              str
            ])
          );

        options = {
          ENABLE_GROUP_DELETION = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = ''
              Whether users can delete groups. Deleted groups can be restored for 30 days,
              after which a daily timer purges them. Requires `CRON_SECRET` to be set in
              [](#opt-services.spliit.environmentFile).
            '';
          };

          HOSTNAME = lib.mkOption {
            type = lib.types.str;
            default = "127.0.0.1";
            example = "0.0.0.0";
            description = "Address to listen on.";
          };

          PORT = lib.mkOption {
            type = lib.types.port;
            default = 3000;
            description = "Port to listen on.";
          };

          POSTGRES_PRISMA_URL = mkDatabaseUrlOption "PostgreSQL connection string used by the application.";

          POSTGRES_URL_NON_POOLING = mkDatabaseUrlOption ''
            PostgreSQL connection string used for database migrations.
            Only differs from `POSTGRES_PRISMA_URL` if that one goes through a connection pooler.
          '';
        };
      };
      default = { };
      example = {
        BASE_URL = "https://spliit.example.com";
        DEFAULT_CURRENCY_CODE = "CAD";
      };
      description = ''
        Environment variables for Spliit, see
        <https://github.com/spliit-app/spliit#configuration> for the available ones.
        These are world-readable in the Nix store, so put secrets in
        [](#opt-services.spliit.environmentFile) instead.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.postgresql = lib.mkIf cfg.database.createLocally {
      enable = true;
      ensureDatabases = [ "spliit" ];
      ensureUsers = [
        {
          name = "spliit";
          ensureDBOwnership = true;
        }
      ];
    };

    systemd.services.spliit = {
      description = "Spliit expense sharing web application";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [
        "network-online.target"
      ]
      ++ lib.optional cfg.database.createLocally "postgresql.target";
      requires = lib.optional cfg.database.createLocally "postgresql.target";

      inherit environment;

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = environmentFiles;
        Restart = "on-failure";
        RestartSec = 5;
        # Node.js exits with 128 + SIGTERM when stopped.
        SuccessExitStatus = 143;

        DynamicUser = true;
        User = "spliit";
        CacheDirectory = "spliit";
        CacheDirectoryMode = "0700";
        UMask = "0077";

        # Hardening
        CapabilityBoundingSet = "";
        LockPersonality = true;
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
          # Used by Node.js to enumerate network interfaces.
          "AF_NETLINK"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
      };
    };

    systemd.services.spliit-purge = lib.mkIf cfg.settings.ENABLE_GROUP_DELETION {
      description = "Purge deleted Spliit groups";
      requisite = [ "spliit.service" ];
      after = [ "spliit.service" ];
      inherit environment;

      # The header is passed through stdin to keep the secret out of the process list.
      script = ''
        echo "Authorization: Bearer $CRON_SECRET" | ${lib.getExe pkgs.curl} \
          --silent --show-error --fail-with-body --header @- \
          --retry 10 --retry-delay 5 --retry-connrefused \
          "http://${host}:$PORT/api/cron/purge-deleted-groups"
      '';

      serviceConfig = {
        Type = "oneshot";
        EnvironmentFile = environmentFiles;
        DynamicUser = true;
        CapabilityBoundingSet = "";
        PrivateDevices = true;
        ProtectHome = true;
        ProtectKernelTunables = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
        ];
      };
    };

    systemd.timers.spliit-purge = lib.mkIf cfg.settings.ENABLE_GROUP_DELETION {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "daily";
        RandomizedDelaySec = "1h";
        Persistent = true;
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ n3tcat ];
}
