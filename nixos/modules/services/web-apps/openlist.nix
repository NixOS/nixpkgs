{
  config,
  lib,
  pkgs,
  utils,
  ...
}:

let
  cfg = config.services.openlist;
  settingsFormat = pkgs.formats.json { };

  certFile = cfg.settings.scheme.cert_file or null;
  keyFile = cfg.settings.scheme.key_file or null;

  secretType = lib.types.submodule {
    options = {
      _secret = lib.mkOption {
        type = lib.types.externalPath;
        description = "Path to a file containing the secret value.";
      };

      quote = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether the secret file contains a JSON string (`true`, the default)
          or a JSON value to be parsed (`false`).
        '';
      };
    };
  };

  secretsReplacement = utils.genJqSecretsReplacement {
    loadCredential = true;
  } cfg.settings "/run/openlist/new";
in
{
  options = {
    services.openlist = {
      enable = lib.mkEnableOption "OpenList, a file list program";

      stateDir = lib.mkOption {
        type = lib.types.externalPath;
        default = "/var/lib/openlist";
        description = ''
          OpenList stores data and config file in this directory. Corresponds to
          the `--data` CLI argument. The path must be absolute and outside the
          Nix store.
        '';
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = "openlist";
        description = "OpenList user name. The default `openlist` user is created if it does not exist.";
      };

      group = lib.mkOption {
        type = lib.types.str;
        default = "openlist";
        description = "OpenList group name. The default `openlist` group is created if it does not exist.";
      };

      mutableConfig = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow OpenList to persist settings in the config file.";
      };

      extraFlags = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [
          "--dev"
          "--no-prefix"
        ];
        description = "Extra flags passed to the `OpenList server` command. Use this to pass CLI arguments such as `--debug`, `--dev`, `--no-prefix`, or `--force-bin-dir`.";
      };

      package = lib.mkPackageOption pkgs "openlist" { };

      extraPackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        example = lib.literalExpression "[ pkgs.ffmpeg-headless ]";
        description = "Additional packages to add to the service's `PATH` environment variable. For video thumbnail support, add `pkgs.ffmpeg-headless`.";
      };

      settings = lib.mkOption {
        type = lib.types.submodule {
          freeformType = settingsFormat.type;
          options = {
            force = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = ''
                OpenList reads configuration from environment variables unless
                this is true. The module defaults to true so that the generated
                configuration file is authoritative.
              '';
            };

            jwt_secret = lib.mkOption {
              type = lib.types.nullOr secretType;
              default = null;
              example = {
                _secret = "/run/secrets/openlist-jwt";
              };
              description = ''
                The secret used to sign the JWT token. Use a random string.
                Set this to an attribute set containing `_secret` to read the
                value from a file.

                This setting is optional. However, if `mutableConfig` is set to false and
                this option is not configured, OpenList will generate a different
                `jwt_secret` each time it restarts. This may affect the functionality
                of the `sign` feature as well as session persistence.
              '';
            };

            temp_dir = lib.mkOption {
              type = lib.types.str;
              default = "/tmp";
              description = ''
                Directory for temporary files. The default `/tmp` is private to
                the service because the module enables `PrivateTmp`. If you
                change it, make sure the service can write to the directory.
              '';
            };

            database = {
              password = lib.mkOption {
                type = lib.types.nullOr secretType;
                default = null;
                example = {
                  _secret = "/run/secrets/openlist-db-password";
                };
                description = "Database password. Only used when `database.type` is `mysql` or `postgres`. Set to an attribute set containing `_secret` to reference a secret file.";
              };

              db_file = lib.mkOption {
                type = lib.types.str;
                default = "${cfg.stateDir}/data.db";
                defaultText = lib.literalExpression ''"''${config.services.openlist.stateDir}/data.db"'';
                description = "Database location. Only used when `database.type` is `sqlite3`.";
              };

              dsn = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str secretType);
                default = null;
                example = {
                  _secret = "/run/secrets/openlist-db-dsn";
                };
                description = ''
                  Custom DSN connection string. If set, overrides all other database
                  connection options (`host`, `port`, `user`, `password`, `name`,
                  `ssl_mode`). Useful for advanced connection parameters not exposed
                  as individual options. Set this to an attribute set containing
                  `_secret` to read the DSN from a file.

                  Example (MySQL):
                    `root:password@unix(/run/mysqld/mysqld.sock)/testdb?charset=utf8mb4&parseTime=True&loc=Local`

                  Example (PostgreSQL):
                    `user=username password=password host=/run/postgresql dbname=dbname port=5432 sslmode=disable`

                  For more details, see <https://gorm.io/docs/connecting_to_the_database.html>.
                '';
              };
            };

            scheme = {
              address = lib.mkOption {
                type = lib.types.str;
                default = "[::1]";
                description = "The http/https address to listen on.";
              };
              http_port = lib.mkOption {
                type = lib.types.nullOr lib.types.port;
                default = 5244;
                apply = v: if v != null then v else -1;
                description = "The http port to listen on, default `5244`, set it to `null` to disable http.";
              };
              https_port = lib.mkOption {
                type = lib.types.nullOr lib.types.port;
                default = null;
                apply = v: if v != null then v else -1;
                description = "The https port to listen on, default `null`, set it to non `null` to enable https.";
              };
              cert_file = lib.mkOption {
                type = lib.types.nullOr lib.types.path;
                default = null;
                example = "/var/lib/acme/example.org/fullchain.pem";
                description = "Path to the TLS certificate file, loaded into the service via systemd `LoadCredential`.";
              };
              key_file = lib.mkOption {
                type = lib.types.nullOr lib.types.externalPath;
                default = null;
                example = "/var/lib/acme/example.org/key.pem";
                description = "Path to the TLS private key file, loaded into the service via systemd `LoadCredential`.";
              };
            };
          };
        };
        default = { };
        apply = lib.filterAttrsRecursive (_: v: v != null);
        description = ''
          The OpenList configuration, see <https://doc.oplist.org/configuration/configuration>
          for possible options.

          Options containing secret data can be set to an attribute set with
          `_secret` pointing to a file that contains the value. Set
          `quote = false` when the file contains a JSON value instead of a JSON
          string.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    users = {
      users.openlist = lib.mkIf (cfg.user == "openlist") {
        description = "OpenList user";
        isSystemUser = true;
        group = cfg.group;
      };
      groups.openlist = lib.mkIf (cfg.group == "openlist") { };
    };

    systemd.tmpfiles.settings."10-openlist" = lib.mkIf (cfg.stateDir != "/var/lib/openlist") {
      "${cfg.stateDir}" = {
        d = {
          mode = "0700";
          user = cfg.user;
          group = cfg.group;
        };
      };
    };

    systemd.services.openlist = {
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      preStart = ''
        ${secretsReplacement.script}
      ''
      + lib.optionalString cfg.mutableConfig ''
        if [ -e "${cfg.stateDir}/config.json" ]; then
          cp "${cfg.stateDir}/config.json" /run/openlist/old
          ${lib.getExe pkgs.jq} -s '.[0] * .[1]' /run/openlist/old /run/openlist/new > /run/openlist/result
          mv /run/openlist/result /run/openlist/new
          rm -f /run/openlist/old
        fi
      ''
      + lib.optionalString (certFile != null) ''
        ${lib.getExe pkgs.jq} --arg cert "''${CREDENTIALS_DIRECTORY}/tls-cert" \
          '.scheme.cert_file = $cert' /run/openlist/new > /run/openlist/tls-cert.json
        mv /run/openlist/tls-cert.json /run/openlist/new
      ''
      + lib.optionalString (keyFile != null) ''
        ${lib.getExe pkgs.jq} --arg key "''${CREDENTIALS_DIRECTORY}/tls-key" \
          '.scheme.key_file = $key' /run/openlist/new > /run/openlist/tls-key.json
        mv /run/openlist/tls-key.json /run/openlist/new
      ''
      + ''
        mv /run/openlist/new "${cfg.stateDir}/config.json"
      '';

      serviceConfig =
        let
          isDefaultStateDir = cfg.stateDir == "/var/lib/openlist";
          needPerm =
            (cfg.settings.scheme.http_port > 0 && cfg.settings.scheme.http_port < 1024)
            || (cfg.settings.scheme.https_port > 0 && cfg.settings.scheme.https_port < 1024);
        in
        {
          User = cfg.user;
          Group = cfg.group;
          Type = "simple";

          ExecStart = utils.escapeSystemdExecArgs (
            [
              (lib.getExe cfg.package)
              "server"
              "--log-std"
              "--data"
              cfg.stateDir
            ]
            ++ cfg.extraFlags
          );

          Restart = "on-failure";
          RestartSec = "10s";

          StateDirectory = lib.optional isDefaultStateDir "openlist";
          StateDirectoryMode = lib.mkIf isDefaultStateDir "0700";
          RuntimeDirectory = [ "openlist" ];
          RuntimeDirectoryMode = "0700";
          WorkingDirectory = cfg.stateDir;

          LoadCredential =
            lib.optional (certFile != null) "tls-cert:${certFile}"
            ++ lib.optional (keyFile != null) "tls-key:${keyFile}"
            ++ secretsReplacement.credentials;

          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
          PrivateUsers = !needPerm;
          NoNewPrivileges = true;
          ReadWritePaths = lib.mkIf (!isDefaultStateDir) [ cfg.stateDir ];
          RestrictSUIDSGID = true;
          RemoveIPC = true;
          PrivateDevices = true;
          ProtectClock = true;
          ProtectControlGroups = true;
          ProtectKernelLogs = true;
          ProtectKernelModules = true;
          ProtectKernelTunables = true;
          ProtectHostname = true;
          ProtectProc = "invisible";
          LockPersonality = true;
          RestrictNamespaces = true;
          RestrictRealtime = true;
          SystemCallArchitectures = "native";
          MemoryDenyWriteExecute = true;
          UMask = "0077";
          SystemCallFilter = [
            "@system-service"
            "~@privileged"
            "~@resources"
          ];
          AmbientCapabilities = lib.optional needPerm "CAP_NET_BIND_SERVICE";
          CapabilityBoundingSet = if needPerm then [ "CAP_NET_BIND_SERVICE" ] else [ "" ];
        };

      path = cfg.extraPackages;
    };
  };

  meta = {
    doc = ./openlist.md;
    maintainers = with lib.maintainers; [ knightfemale ];
  };
}
