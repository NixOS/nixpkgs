{
  lib,
  config,
  options,
  pkgs,
  ...
}:
let
  cfg = config.services.jellystat;

  defaultUser = "jellystat";
  defaultGroup = "jellystat";

  # StateDirectory= only manages paths below /var/lib.
  stateDir = lib.removePrefix "/var/lib/" cfg.dataDir;
  useStateDirectory = lib.hasPrefix "/var/lib/" cfg.dataDir;

  toEnvValue = v: if lib.isBool v then lib.boolToString v else toString v;

  secretFiles = lib.filterAttrs (_: v: v != null) cfg.secretFiles;

  # Jellystat v2 must not reuse a Jellystat v1 database, which systems from
  # before 27.05 may still have under the name `jellystat`.
  defaultDatabase =
    if lib.versionOlder config.system.stateVersion "27.05" then "jellystat_v2" else "jellystat";

  # Variables of Jellystat v1 that v2 no longer reads, and what replaces them.
  v1Variables = {
    JS_PORT = "services.jellystat.port";
    JS_LISTEN_IP = "services.jellystat.listenAddress";
    JS_BASE_URL = "nothing: v2 can only be served from the root of a domain";
    JS_ENV_DIR = "nothing";
    POSTGRES_IP = "services.jellystat.settings.DB_HOST";
    POSTGRES_PORT = "services.jellystat.settings.DB_PORT";
    POSTGRES_USER = "services.jellystat.settings.DB_USERNAME";
    POSTGRES_DB = "services.jellystat.settings.DB_NAME";
    POSTGRES_PASSWORD = "services.jellystat.secretFiles.DB_PASSWORD";
    JWT_SECRET = "services.jellystat.secretFiles.JWT_KEY";
  };
  # Whether the configuration chose a database itself, rather than relying on
  # the default, which changed with Jellystat v2.
  databaseNameSet = lib.any (def: def ? DB_NAME) options.services.jellystat.settings.definitions;

  usedV1Variables = lib.filter (name: cfg.settings ? ${name} || cfg.secretFiles ? ${name}) (
    lib.attrNames v1Variables
  );
in
{
  options.services.jellystat = {
    enable = lib.mkEnableOption "Jellystat, a statistics app for Jellyfin and Emby";

    package = lib.mkPackageOption pkgs "jellystat" { };

    openFirewall = lib.mkEnableOption "opening the firewall for Jellystat's HTTP port";

    port = lib.mkOption {
      type = lib.types.port;
      default = 3000;
      description = "Port Jellystat listens on.";
    };

    listenAddress = lib.mkOption {
      type = lib.types.str;
      default = "0.0.0.0";
      example = "[::]";
      description = "Address Jellystat listens on. Wrap IPv6 addresses in brackets.";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = defaultUser;
      description = ''
        User account under which Jellystat runs. The user is only created
        automatically when left at the default.
      '';
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = defaultGroup;
      description = ''
        Group under which Jellystat runs. The group is only created
        automatically when left at the default.
      '';
    };

    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/jellystat";
      description = ''
        Persistent Jellystat state directory. Backups are kept in its
        `backups` subdirectory.

        Directories below {file}`/var/lib` are managed with systemd's
        `StateDirectory=`, other locations with systemd-tmpfiles.
      '';
    };

    database.createLocally = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to create a local PostgreSQL database for Jellystat.
        Jellystat connects to it over a Unix socket using peer
        authentication, so no password is required.
      '';
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType = lib.types.attrsOf (
          lib.types.oneOf [
            lib.types.bool
            lib.types.int
            lib.types.str
          ]
        );

        options = {
          DB_HOST = lib.mkOption {
            type = lib.types.str;
            default = "/run/postgresql";
            description = ''
              PostgreSQL host, or the directory containing its Unix socket.
            '';
          };

          DB_PORT = lib.mkOption {
            type = lib.types.port;
            default = config.services.postgresql.settings.port;
            defaultText = lib.literalExpression "config.services.postgresql.settings.port";
            description = "PostgreSQL port.";
          };

          DB_USERNAME = lib.mkOption {
            type = lib.types.str;
            default = cfg.user;
            defaultText = lib.literalExpression "config.services.jellystat.user";
            description = "PostgreSQL user.";
          };

          DB_NAME = lib.mkOption {
            type = lib.types.str;
            default = defaultDatabase;
            defaultText = lib.literalExpression ''
              if lib.versionOlder config.system.stateVersion "27.05" then "jellystat_v2" else "jellystat"
            '';
            description = ''
              PostgreSQL database name. Jellystat v2 needs a database of its
              own: do not point it at a Jellystat v1 database.
            '';
          };
        };
      };
      default = { };
      example = {
        TZ = "Australia/Brisbane";
        REJECT_SELF_SIGNED_CERTIFICATES = false;
      };
      description = ''
        Environment variables passed to Jellystat. See the
        [upstream documentation](https://github.com/JellyStat/Jellystat#environment-variables)
        for the available variables. Secrets belong in
        {option}`services.jellystat.secretFiles` instead.
      '';
    };

    secretFiles = lib.mkOption {
      type = lib.types.submodule {
        freeformType = lib.types.attrsOf lib.types.path;

        options = {
          JWT_KEY = lib.mkOption {
            type = lib.types.path;
            description = ''
              Path to a file containing the key that signs sign-in tokens. It
              must be at least 32 characters long, for example the output of
              `openssl rand -base64 48`.
            '';
          };

          DB_PASSWORD = lib.mkOption {
            type = lib.types.nullOr lib.types.path;
            default = null;
            description = ''
              Path to a file containing the PostgreSQL password. Not needed when
              {option}`services.jellystat.database.createLocally` is enabled.
            '';
          };
        };
      };
      example = lib.literalExpression ''
        {
          JWT_KEY = "/run/secrets/jellystat-jwt";
          JS_GEOLITE_LICENSE_KEY = "/run/secrets/geolite-key";
        }
      '';
      description = ''
        Files whose contents are exported as environment variables, keyed by
        variable name. They are passed to the service with systemd
        `LoadCredential=` and never copied into the Nix store.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.database.createLocally -> cfg.settings.DB_USERNAME == cfg.user;
        message = ''
          services.jellystat.database.createLocally uses peer authentication, so settings.DB_USERNAME must equal services.jellystat.user.
        '';
      }
      {
        assertion = !cfg.database.createLocally -> cfg.secretFiles.DB_PASSWORD != null;
        message = ''
          services.jellystat.secretFiles.DB_PASSWORD must be set when
          services.jellystat.database.createLocally is disabled.
        '';
      }
      {
        assertion = usedV1Variables == [ ];
        message = ''
          Jellystat v2 no longer reads these Jellystat v1 variables, set in services.jellystat.settings or services.jellystat.secretFiles:
          ${lib.concatMapStrings (name: "\n  - ${name}: use ${v1Variables.${name}}") usedV1Variables}

          See the Jellystat section of the NixOS manual for migrating from v1.
        '';
      }
    ];

    warnings = lib.optional (lib.versionOlder config.system.stateVersion "27.05" && !databaseNameSet) ''
      services.jellystat now runs Jellystat v2, a rewrite that needs a new database. It uses the local database `${cfg.settings.DB_NAME}`, and leaves a Jellystat v1 database `jellystat` untouched. Only the watch history carries over from v1, by restoring a v1 backup in v2: see the Jellystat section of the NixOS manual.

      Set services.jellystat.settings.DB_NAME to silence this warning.
    '';

    services.jellystat.settings = lib.mapAttrs (_: lib.mkDefault) {
      ASPNETCORE_URLS = "http://${cfg.listenAddress}:${toString cfg.port}";
    };

    users = {
      users = lib.mkIf (cfg.user == defaultUser) {
        ${defaultUser} = {
          description = "Jellystat service user";
          inherit (cfg) group;
          isSystemUser = true;
        };
      };
      groups = lib.mkIf (cfg.group == defaultGroup) { ${defaultGroup} = { }; };
    };

    systemd.tmpfiles.settings."10-jellystat" = lib.mkIf (!useStateDirectory) (
      lib.genAttrs
        [
          cfg.dataDir
          "${cfg.dataDir}/backups"
        ]
        (_: {
          d = {
            inherit (cfg) user group;
            mode = ":0750";
          };
        })
    );

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];

    services.postgresql = lib.mkIf cfg.database.createLocally {
      enable = true;
      ensureDatabases = [ cfg.settings.DB_NAME ];
      ensureUsers = [ { name = cfg.settings.DB_USERNAME; } ];
    };

    # ensureDBOwnership only works when the database and user share a name.
    systemd.services.postgresql-setup.postStart = lib.mkIf cfg.database.createLocally ''
      psql -tAc ${lib.escapeShellArg ''ALTER DATABASE "${cfg.settings.DB_NAME}" OWNER TO "${cfg.settings.DB_USERNAME}"''}
    '';

    systemd.services.jellystat = {
      description = "Jellystat service";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ] ++ lib.optional cfg.database.createLocally "postgresql.target";
      requires = lib.optional cfg.database.createLocally "postgresql.target";
      wants = [ "network-online.target" ];

      # Jellystat refuses to start when DB_PASSWORD is undefined, even though
      # peer authentication does not use it.
      environment =
        lib.optionalAttrs (cfg.secretFiles.DB_PASSWORD == null) { DB_PASSWORD = ""; }
        // lib.mapAttrs (_: toEnvValue) cfg.settings
        // {
          JS_BACKUP_DIR = "${cfg.dataDir}/backups";
          # ASP.NET Core keeps its data protection keys below $HOME.
          HOME = cfg.dataDir;
        };

      script = ''
        ${lib.concatMapStrings (name: ''
          export ${name}="$(< "$CREDENTIALS_DIRECTORY/${name}")"
        '') (lib.attrNames secretFiles)}
      ''
      + lib.optionalString cfg.database.createLocally ''
        # Jellystat v2 would run its migrations on top of a Jellystat v1 database.
        if [ -n "$(${lib.getExe' config.services.postgresql.package "psql"} \
          -h ${lib.escapeShellArg cfg.settings.DB_HOST} -p ${toString cfg.settings.DB_PORT} \
          -d ${lib.escapeShellArg cfg.settings.DB_NAME} \
          -tAc "SELECT to_regclass('public.jf_playback_activity')")" ]; then
          echo "Database ${cfg.settings.DB_NAME} belongs to Jellystat v1. Set services.jellystat.settings.DB_NAME to a new database; see the Jellystat section of the NixOS manual." >&2
          exit 1
        fi
      ''
      + ''
        exec ${lib.getExe cfg.package}
      '';

      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;
        LoadCredential = lib.mapAttrsToList (name: file: "${name}:${file}") secretFiles;
        StateDirectory = lib.mkIf useStateDirectory [
          stateDir
          "${stateDir}/backups"
        ];
        StateDirectoryMode = ":0750";
        Restart = "always";
        RestartSec = "5s";
      };
    };
  };

  meta = {
    maintainers = with lib.maintainers; [ mistyttm ];
    doc = ./jellystat.md;
  };
}
