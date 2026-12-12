{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.services.ntfy-sh;
  opt = options.services.ntfy-sh;

  isSqlite = cfg.database.type == "sqlite";
  dbURL =
    if cfg.database.host == "localhost" then
      # Use Unix socket connection with peer authentication by default.
      "postgres:///${cfg.database.name}?host=/run/postgresql&user=${cfg.database.user}"
    else
      "postgres://${cfg.database.user}@${cfg.database.host}/${cfg.database.name}";

  settingsFormat = pkgs.formats.yaml { };
in

{
  imports = [
    (lib.mkRemovedOptionModule [
      "services"
      "ntfy-sh"
      "user"
    ] "ntfy-sh is now a DynamicUser service, so a static user is no longer needed.")
    (lib.mkRemovedOptionModule [
      "services"
      "ntfy-sh"
      "group"
    ] "ntfy-sh is now a DynamicUser service, so a static group is no longer needed.")
  ];

  options.services.ntfy-sh = {
    enable = lib.mkEnableOption "[ntfy-sh](https://ntfy.sh), a push notification service";

    package = lib.mkPackageOption pkgs "ntfy-sh" { };

    nginx = {
      enable = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = "Whether to set up an nginx virtual host.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 2586;
        description = "Internal port for ntfy to listen to.";
      };

      virtualHost = lib.mkOption {
        type = lib.types.nonEmptyStr;
        example = "push.example.com";
        description = "Virtual host to use for nginx.";
      };
    };

    database.type = lib.mkOption {
      type = lib.types.enum [
        "sqlite"
        "postgresql"
      ];

      default = if lib.versionAtLeast config.system.stateVersion "27.05" then "postgresql" else "sqlite";
      defaultText = lib.literalExpression ''
        if lib.versionAtLeast config.system.stateVersion "27.05" then
          "postgresql"
        else
          "sqlite";
      '';

      description = ''
        Which database backend to use for storage.
        The `config.services.ntfy-sh.database` are only used when a local PostgreSQL database is selected.

        ::: {.note}
        `"postgresql"` is recommended for new deployments. `"sqlite"` is the
        backend used by legacy installations.
        For migration to postgresql see the upstream [migration script].
        :::

        [migration script]: https://github.com/binwiederhier/ntfy/blob/main/tools/pgimport
      '';
    };

    database.createLocally = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to create database and user on the local machine if they do not exist.
        This includes enabling the configured database service and setting up
        authentication for the configured user.
      '';
    };

    database.name = lib.mkOption {
      type = lib.types.str;
      default = "ntfy-sh";
      description = ''
        Database to use for storage. Will be created automatically if it does not exist
        and `config.${opt.database.createLocally}` is set.
      '';
    };

    database.user = lib.mkOption {
      type = lib.types.str;
      default = "ntfy-sh";
      description = ''
        Username for database connections. This defaults to the database name so that
        `ensureDBOwnership` works (it requires user and database names to match).
      '';
    };

    database.host = lib.mkOption {
      type = lib.types.str;
      default = "localhost";
      description = ''
        Database host name. `localhost` is treated specially and inserts systemd
        dependencies, other hostnames or IP addresses of the local machine do not.
      '';
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType = settingsFormat.type;
        options = {
          base-url = lib.mkOption {
            type = lib.types.str;
            example = "https://ntfy.example";
            description = ''
              Public facing base URL of the service

              This setting is required for any of the following features:
              - attachments (to return a download URL)
              - e-mail sending (for the topic URL in the email footer)
              - iOS push notifications for self-hosted servers
                (to calculate the Firebase poll_request topic)
              - Matrix Push Gateway (to validate that the pushkey is correct)
            '';
          };
        };
      };

      default = { };

      example = lib.literalExpression ''
        {
          listen-http = ":8080";
        }
      '';

      description = ''
        Configuration for ntfy.sh, supported values are [here](https://ntfy.sh/docs/config/#config-options).
      '';
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/run/secrets/ntfy";
      description = ''
        Path to a file containing extra ntfy environment variables in the systemd `EnvironmentFile`
        format. Refer to the [documentation](https://docs.ntfy.sh/config/) for config options.

        This can be used to pass secrets such as creating declarative users or token without putting them in the Nix store.
      '';
    };
  };

  config =
    let
      configuration = settingsFormat.generate "server.yml" cfg.settings;
    in
    lib.mkIf cfg.enable {
      # to configure access control via the cli
      environment = {
        etc."ntfy/server.yml".source = configuration;
        systemPackages = [ cfg.package ];
      };

      services.ntfy-sh.settings = {
        listen-http =
          if cfg.nginx.enable then "[::1]:${toString cfg.nginx.port}" else lib.mkDefault "[::1]:2586";
        attachment-cache-dir = lib.mkDefault "/var/lib/ntfy-sh/attachments";

        database-url = lib.mkIf (!isSqlite) (lib.mkDefault dbURL);

        # PostgreSQL only works when cache-file, auth-file, and web-push-file are unset.
        auth-file = lib.mkIf isSqlite (lib.mkDefault "/var/lib/ntfy-sh/user.db");
        cache-file = lib.mkIf isSqlite (lib.mkDefault "/var/lib/ntfy-sh/cache-file.db");
      };

      services.postgresql = lib.mkIf (cfg.database.createLocally && (!isSqlite)) {
        enable = true;
        ensureDatabases = [ cfg.database.name ];
        ensureUsers = [
          {
            name = cfg.database.user;
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.services.ntfy-sh = {
        description = "Push notifications server";

        wantedBy = [ "multi-user.target" ];
        requires = lib.mkIf (!isSqlite) [ "postgresql.target" ];
        after = [ "network.target" ] ++ lib.optional (!isSqlite) "postgresql.target";

        serviceConfig = {
          ExecStart = "${cfg.package}/bin/ntfy serve -c ${configuration}";
          StateDirectory = "ntfy-sh";
          RuntimeDirectory = "ntfy-sh";

          DynamicUser = true;
          AmbientCapabilities = "CAP_NET_BIND_SERVICE";
          PrivateTmp = true;
          NoNewPrivileges = true;
          CapabilityBoundingSet = "CAP_NET_BIND_SERVICE";
          ProtectSystem = "full";
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectKernelLogs = true;
          ProtectControlGroups = true;
          PrivateDevices = true;
          RestrictSUIDSGID = true;
          RestrictNamespaces = true;
          RestrictRealtime = true;
          MemoryDenyWriteExecute = true;
          # Upstream Recommendation
          LimitNOFILE = 20500;
          EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
        };
      };

      services.nginx = lib.mkIf cfg.nginx.enable {
        enable = lib.mkDefault true;

        virtualHosts."${cfg.nginx.virtualHost}" = {
          forceSSL = lib.mkDefault true;

          locations."/" = {
            proxyPass = "http://[::1]:${toString cfg.nginx.port}";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_connect_timeout 3m;
              proxy_send_timeout 3m;
              proxy_read_timeout 3m;
              client_max_body_size 0;
            '';
          };
        };
      };
    };
}
