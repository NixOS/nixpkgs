{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.liberaforms;

  format = pkgs.formats.pythonVars { };
  settingsFile = format.generate "dotenv" cfg.settings;

  stateDir = "/var/lib/liberaforms";
in

{
  imports = [
    ./reverse-proxy.nix
  ];

  options.services.liberaforms = {
    enable = lib.mkEnableOption "LiberaForms";
    package = lib.mkPackageOption pkgs "liberaforms" { };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8000;
      description = "Liberaforms service port.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Open the ports in the firewall";
    };

    database = {
      createLocally = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to create the PostgreSQL database and user locally.
          Disable this when using an external PostgreSQL server.
        '';
      };

      host = lib.mkOption {
        type = lib.types.str;
        default = "/run/postgresql";
        example = "db.example.com";
        description = "Database host address or Unix socket directory.";
      };

      port = lib.mkOption {
        type = lib.types.nullOr lib.types.port;
        default = null;
        example = 5432;
        description = "Database port.";
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = "liberaforms";
        description = "Database name.";
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = "liberaforms";
        description = "Database user.";
      };

      passwordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.externalPath;
        default = null;
        example = "/run/keys/liberaforms-db-password";
        description = ''
          File containing the password for `database.user`.
          Not required when `database.createLocally` is enabled,
          because local connections use peer authentication over the Unix socket.
        '';
      };
    };

    secrets = {
      keyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.externalPath;
        default = null;
        example = "/run/keys/liberaforms-secret-key";
        description = ''
          File containing the secret key for session management and CSRF protection.
          Generate with: python3 -c 'import secrets; print(secrets.token_hex(32))'.
        '';
      };

      cryptoFile = lib.mkOption {
        type = lib.types.nullOr lib.types.externalPath;
        default = null;
        example = "/run/keys/liberaforms-crypto-key";
        description = ''
          Encryption key for form data. Required if E2EE_MODE is not DISABLED.
          Generate with: liberaforms-flask cryptokey create
        '';
      };
    };

    settings = lib.mkOption {
      type = lib.types.submodule (lib.modules.importApply ./settings.nix { inherit format; });
      default = { };
      description = ''
        Configuration for LiberaForms, which will be passed as environment variables.
        See <https://codeberg.org/LiberaForms/server/src/branch/main/dotenv.example>.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.secrets.keyFile != null;
        message = "`services.liberaforms.secrets.keyFile` must be set to a file containing the secret key.";
      }
      {
        assertion = !(cfg.settings ? SECRET_KEY);
        message = "Use `services.liberaforms.secrets.keyFile`, instead.";
      }
      {
        assertion = !(cfg.settings ? CRYPTO_KEY);
        message = "Use `services.liberaforms.secrets.cryptoFile`, instead.";
      }
      {
        assertion = !(cfg.database.createLocally && (cfg.database.user != "liberaforms"));
        message = ''
          `services.liberaforms.database.user` must be "liberaforms" when
          `services.liberaforms.database.createLocally` is enabled,
          because local connections use peer authentication.
        '';
      }
    ];

    systemd.services.liberaforms = {
      description = "LiberaForms";
      wantedBy = [ "multi-user.target" ];
      requires = lib.optional cfg.database.createLocally "postgresql.target";
      after = [ "network.target" ] ++ lib.optional cfg.database.createLocally "postgresql.target";
      environment = {
        ENV_FILE = settingsFile;
        UPLOADS_DIR = "${stateDir}/uploads";

        PGDATABASE = cfg.database.name;
        PGHOST = cfg.database.host;
        PGUSER = cfg.database.user;
      }
      // lib.optionalAttrs (cfg.database.port != null) {
        PGPORT = toString cfg.database.port;
      };
      serviceConfig = {
        User = "liberaforms";
        Group = "liberaforms";
        Restart = "on-failure";
        RestartSec = 5;
        CacheDirectory = "liberaforms";
        LogsDirectory = "liberaforms";
        StateDirectory = "liberaforms";
        WorkingDirectory = stateDir;
        LoadCredential = [
          "secret-key:${cfg.secrets.keyFile}"
        ]
        ++ lib.optional (cfg.secrets.cryptoFile != null) "crypto-key:${cfg.secrets.cryptoFile}"
        ++ lib.optional (cfg.database.passwordFile != null) "db-password:${cfg.database.passwordFile}";
      };
      unitConfig = {
        StartLimitBurst = 5;
        StartLimitInterval = 100;
      };
      path = [ cfg.package ];
      script = ''
        export SECRET_KEY="$(<"$CREDENTIALS_DIRECTORY/secret-key")"

        ${lib.optionalString (cfg.secrets.cryptoFile != null) ''
          export CRYPTO_KEY="$(<"$CREDENTIALS_DIRECTORY/crypto-key")"
        ''}

        ${lib.optionalString (cfg.database.passwordFile != null) ''
          export PGPASSWORD="$(<"$CREDENTIALS_DIRECTORY/db-password")"
        ''}

        liberaforms-flask database upgrade
        exec liberaforms --bind "127.0.0.1:${toString cfg.port}"
      '';
    };

    services.postgresql = lib.mkIf cfg.database.createLocally {
      enable = true;
      ensureUsers = [
        {
          name = cfg.database.user;
          ensureDBOwnership = true;
        }
      ];
      ensureDatabases = [ cfg.database.name ];
    };

    users = {
      users.liberaforms = {
        isSystemUser = true;
        group = "liberaforms";
      };
      groups.liberaforms = { };
    };

    networking.firewall.allowedTCPPorts = lib.mkIf (cfg.openFirewall && !cfg.reverseProxy.enable) [
      cfg.port
    ];
  };
}
