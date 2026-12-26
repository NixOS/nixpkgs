{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  inherit (lib)
    elem
    getExe
    mapAttrs
    mkEnableOption
    mkIf
    mkMerge
    mkPackageOption
    mkOption
    mkRemovedOptionModule
    mkRenamedOptionModule
    types
    optional
    optionalString
    ;

  cfg = config.services.lasuite-meet;

  pythonEnvironment = mapAttrs (
    _: value:
    if value == null then
      "None"
    else if value == true then
      "True"
    else if value == false then
      "False"
    else
      toString value
  ) cfg.settings;

  commonSystemdConfig = {
    after = [
      "network.target"
    ]
    ++ (optional cfg.postgresql.createLocally "postgresql.service")
    ++ (optional cfg.redis.createLocally "redis-lasuite-meet.service");

    wants =
      (optional cfg.postgresql.createLocally "postgresql.service")
      ++ (optional cfg.redis.createLocally "redis-lasuite-meet.service");

    environment = pythonEnvironment;

    serviceConfig = {
      StateDirectory = "lasuite-meet";
      WorkingDirectory = "/var/lib/lasuite-meet";

      User = "lasuite-meet";
      DynamicUser = true;
      SupplementaryGroups = mkIf cfg.redis.createLocally [
        config.services.redis.servers.lasuite-meet.group
      ];
      # hardening
      AmbientCapabilities = "";
      CapabilityBoundingSet = [ "" ];
      DevicePolicy = "closed";
      LockPersonality = true;
      NoNewPrivileges = true;
      PrivateDevices = true;
      PrivateTmp = true;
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
      ProtectSystem = "strict";
      RemoveIPC = true;
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
        "AF_UNIX"
      ];
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      SystemCallArchitectures = "native";
      MemoryDenyWriteExecute = true;
      EnvironmentFile = optional (cfg.environmentFile != null) cfg.environmentFile;
      UMask = "0077";
    };
  };
in
{
  imports = [
    (mkRenamedOptionModule
      [ "services" "lasuite-meet" "backendPackage" ]
      [ "services" "lasuite-meet" "package" ]
    )
    (mkRemovedOptionModule [
      "services"
      "lasuite-meet"
      "frontendPackage"
    ] "services.lasuite-mette.package.frotend should be used instead")
  ];

  options.services.lasuite-meet = {
    enable = mkEnableOption "SuiteNumérique Meet";

    package = mkPackageOption pkgs "lasuite-meet" { };

    addons = mkOption {
      type = types.listOf (
        types.enum [
          "outlook"
        ]
      );
      default = [ ];
      example = ''
        [
          "outlook"
        ]
      '';
      description = "Addons to use and configure";
    };

    bind = mkOption {
      type = types.str;
      default = "unix:/run/lasuite-meet/gunicorn.sock";
      example = "127.0.0.1:8000";
      description = ''
        The path, host/port or file descriptior to bind the gunicorn socket to.

        See  <https://docs.gunicorn.org/en/stable/settings.html#bind> for possible options.
      '';
    };

    enableNginx = mkEnableOption "enable and configure Nginx for reverse proxying" // {
      default = true;
    };

    secretKeyPath = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        Path to the Django secret key.

        The key can be generated using:
        ```
        python3 -c 'import secrets; print(secrets.token_hex())'
        ```

        If not set, the secret key will be automatically generated.
      '';
    };

    postgresql = {
      createLocally = mkEnableOption "Configure local PostgreSQL database server for meet";
    };

    redis = {
      createLocally = mkEnableOption "Configure local Redis cache server for meet";
    };

    livekit = {
      enable = mkEnableOption "Configure local livekit server" // {
        default = true;
      };

      openFirewall = mkEnableOption "Open firewall ports for livekit";

      keyFile = mkOption {
        type = lib.types.path;
        description = ''
          LiveKit key file holding one or multiple application secrets.
          Use `livekit-server generate-keys` to generate a random key name and secret.

          The file should have the YAML format `<keyname>: <secret>`.
          Example:
          `lasuite-meet: f6lQGaHtM5HfgZjIcec3cOCRfiDqIine4CpZZnqdT5cE`

          Individual key/secret pairs need to be passed to clients to connect to this instance.
        '';

      };

      settings = mkOption {
        type = types.attrs;
        default = { };
        description = ''
          Settings to pass to the livekit server.

          See `services.livekit.settings` for more details.
        '';
      };
    };

    gunicorn = {
      extraArgs = mkOption {
        type = types.listOf types.str;
        default = [
          "--name=meet"
          "--workers=3"
        ];
        description = ''
          Extra arguments to pass to the gunicorn process.
        '';
      };
    };

    celery = {
      extraArgs = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = ''
          Extra arguments to pass to the celery process.
        '';
      };
    };

    domain = mkOption {
      type = types.str;
      description = ''
        Domain name of the meet instance.
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = types.lazyAttrsOf (
          types.nullOr (
            types.oneOf [
              types.str
              types.bool
              types.path
              types.int
            ]
          )
        );

        options = {
          DJANGO_CONFIGURATION = mkOption {
            type = types.str;
            internal = true;
            default = "Production";
            description = "The configuration that Django will use";
          };

          DJANGO_SETTINGS_MODULE = mkOption {
            type = types.str;
            internal = true;
            default = "meet.settings";
            description = "The configuration module that Django will use";
          };

          DJANGO_SECRET_KEY_FILE = mkOption {
            type = types.path;
            default =
              if cfg.secretKeyPath == null then "/var/lib/lasuite-meet/django_secret_key" else cfg.secretKeyPath;
            description = "The path to the file containing Django's secret key";
          };

          DJANGO_DATA_DIR = mkOption {
            type = types.path;
            default = "/var/lib/lasuite-meet";
            description = "Path to the data directory";
          };

          DJANGO_ALLOWED_HOSTS = mkOption {
            type = types.str;
            default = if cfg.enableNginx then "localhost,127.0.0.1,${cfg.domain}" else "";
            defaultText = lib.literalExpression ''
              if config.services.lasuite-meet.enableNginx then "localhost,127.0.0.1,''${config.services.lasuite-meet.domain}" else ""
            '';
            description = "Comma-separated list of hosts that are able to connect to the server";
          };

          DB_NAME = mkOption {
            type = types.str;
            default = "lasuite-meet";
            description = "Name of the database";
          };

          DB_USER = mkOption {
            type = types.str;
            default = "lasuite-meet";
            description = "User of the database";
          };

          DB_HOST = mkOption {
            type = types.nullOr types.str;
            default = if cfg.postgresql.createLocally then "/run/postgresql" else null;
            description = "Host of the database";
          };

          REDIS_URL = mkOption {
            type = types.nullOr types.str;
            default =
              if cfg.redis.createLocally then
                "unix://${config.services.redis.servers.lasuite-meet.unixSocket}?db=0"
              else
                null;
            description = "URL of the redis backend";
          };

          CELERY_BROKER_URL = mkOption {
            type = types.nullOr types.str;
            default =
              if cfg.redis.createLocally then
                "redis+socket://${config.services.redis.servers.lasuite-meet.unixSocket}?db=1"
              else
                null;
            description = "URL of the redis backend for celery";
          };

          LIVEKIT_API_URL = mkOption {
            type = types.nullOr types.str;
            default = if cfg.enableNginx && cfg.livekit.enable then "http://${cfg.domain}/livekit" else null;
            defaultText = lib.literalExpression ''
              if config.services.lasuite-meet.enableNginx && config.services.lasuite-meet.livekit.enable then
                "http://$${config.services.lasuite-meet.domain}/livekit"
              else
                null
            '';
            description = "URL to the livekit server";
          };
        };
      };

      default = { };
      example = ''
        {
          DJANGO_ALLOWED_HOSTS = "*";
        }
      '';
      description = ''
        Configuration options of meet.
        See https://github.com/suitenumerique/meet/blob/v${cfg.package.version}/docs/env.md
        `REDIS_URL` and `CELERY_BROKER_URL` are set if `services.lasuite-meet.redis.createLocally` is true.
        `DB_NAME` `DB_USER` and `DB_HOST` are set if `services.lasuite-meet.postgresql.createLocally` is true.
      '';
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        Path to environment file.

        This can be useful to pass secrets to meet via tools like `agenix` or `sops`.
      '';
    };
  };

  config = mkIf cfg.enable {
    systemd.services.lasuite-meet = lib.mkMerge [
      {
        description = "Meet from SuiteNumérique";

        wantedBy = [ "multi-user.target" ];

        preStart = ''
          if [ ! -f .version ]; then
            touch .version
          fi

          ${optionalString (cfg.secretKeyPath == null) ''
            if [[ ! -f /var/lib/lasuite-meet/django_secret_key ]]; then
              (
                umask 0377
                tr -dc A-Za-z0-9 < /dev/urandom | head -c64 | ${pkgs.moreutils}/bin/sponge /var/lib/lasuite-meet/django_secret_key
              )
            fi
          ''}
          if [ "${cfg.package.version}" != "$(cat .version)" ]; then
            ${getExe cfg.package} migrate
            echo -n "${cfg.package.version}" > .version
          fi
        '';

        serviceConfig = {
          # needs to be here so that cronjobs don't nuke it
          RuntimeDirectory = "lasuite-meet";
          BindReadOnlyPaths = "${cfg.package}/share/static:/var/lib/lasuite-meet/static";

          ExecStart = utils.escapeSystemdExecArgs (
            [
              (lib.getExe' cfg.package "gunicorn")
              "--bind=${cfg.bind}"
            ]
            ++ cfg.gunicorn.extraArgs
            ++ [ "meet.wsgi:application" ]
          );
        };
      }
      commonSystemdConfig
    ];

    systemd.services.lasuite-meet-celery = lib.mkMerge [
      {
        description = "Meet Celery broker from SuiteNumérique";

        wantedBy = [ "multi-user.target" ];

        serviceConfig.ExecStart = utils.escapeSystemdExecArgs (
          [ (lib.getExe' cfg.package "celery") ]
          ++ cfg.celery.extraArgs
          ++ [
            "--app=meet.celery_app"
            "worker"
          ]
        );
      }
      commonSystemdConfig
    ];

    systemd.services.lasuite-meet-clean-pending-files = lib.mkMerge [
      {
        description = "Scheduled job to clean up pending uploads from LaSuite Meet";
        startAt = "daily";
        serviceConfig.ExecStart = "${getExe cfg.package} clean_pending_files";
      }
      commonSystemdConfig
    ];

    systemd.services.lasuite-meet-purge-deleted-files = lib.mkMerge [
      {
        description = "Scheduled job to purge deleted files from LaSuite Meet";
        startAt = "daily";
        serviceConfig.ExecStart = "${getExe cfg.package} purge_deleted_files";
      }
      commonSystemdConfig
    ];

    systemd.services.lasuite-meet-purge-inactive-rooms = lib.mkMerge [
      {
        description = "Scheduled job to purge inactive rooms from LaSuite Meet";
        startAt = "daily";
        serviceConfig.ExecStart = "${getExe cfg.package} purge_inactive_rooms";
      }
      commonSystemdConfig
    ];

    services.postgresql = mkIf cfg.postgresql.createLocally {
      enable = true;
      ensureDatabases = [ "lasuite-meet" ];
      ensureUsers = [
        {
          name = "lasuite-meet";
          ensureDBOwnership = true;
        }
      ];
    };

    services.redis.servers.lasuite-meet = mkIf cfg.redis.createLocally { enable = true; };

    services.livekit = mkIf cfg.livekit.enable {
      inherit (cfg.livekit)
        enable
        settings
        keyFile
        openFirewall
        ;
    };

    services.nginx = mkIf cfg.enableNginx {
      enable = true;

      virtualHosts.${cfg.domain} = mkMerge [
        {
          root = cfg.package.frontend;

          extraConfig = ''
            error_page 404 = /index.html;
          '';

          locations."/api" = {
            proxyPass = "http://${cfg.bind}";
            recommendedProxySettings = true;
          };

          locations."/admin" = {
            proxyPass = "http://${cfg.bind}";
            recommendedProxySettings = true;
          };

          locations."/static" = {
            root = "${cfg.package}/share";
          };
        }
        (mkIf cfg.livekit.enable {
          locations."/livekit" = {
            proxyPass = "http://localhost:${toString config.services.livekit.settings.port}";
            recommendedProxySettings = true;
            proxyWebsockets = true;
            extraConfig = ''
              rewrite ^/livekit/(.*)$ /$1 break;
            '';
          };
        })
        (mkIf (elem "outlook" cfg.addons) {
          locations."= /.well-known/windows-app-web-link" = {
            alias = pkgs.writeText "lasuite-meet-winsows-app-web-link.json" ''
              [{
                "packageFamilyName" : "Visio_g3z6ba6vek6vg",
                "paths" : [ "*" ]
              }]
            '';
            extraConfig = ''
              default_type application/json;
              add_header Content-Disposition "attachment; filename=windows-app-web-link";
            '';
          };

          locations."= /addons/outlook/manifest.xml" = {
            alias = pkgs.stdenv.mkDerivation {
              name = "lasuite-meet-manifest.xml";
              buildCommand = ''
                substitute ${cfg.package.addons.outlook}/manifest.xml $out \
                  --replace-fail "__APP_NAME__" "LaSuite Meet" \
                  --replace-fail "https://localhost:3000/" "https://${cfg.domain}/addons/outlook/"
              '';
            };
            extraConfig = ''
              add_header Access-Control-Allow-Origin "*";
              add_header Cache-Control "no-cache, no-store, must-revalidate";
              add_header X-Frame-Options "DENY";
              add_header Content-Security-Policy "frame-ancestors 'none'";
            '';
          };

          locations."/addons/outlook/" = {
            alias = "${cfg.package.addons.outlook}/";
            extraConfig = ''
              error_page 404 =200 /index.html;
              add_header Cache-Control "no-cache, no-store, must-revalidate";
              add_header Pragma "no-cache" always;
              add_header Expires 0 always;

              set $ms_domains "https://*.live.com https://*.office.com https://*.microsoft.com https://*.office365.com https://*.sharepoint.com";

              set $nonce $request_id;

              set $csp "upgrade-insecure-requests; ";
              set $csp "''${csp}frame-ancestors ''${ms_domains}; ";
              set $csp "''${csp}script-src 'nonce-''${nonce}' 'strict-dynamic'; ";
              set $csp "''${csp}connect-src 'self' ''${ms_domains}; ";
              set $csp "''${csp}frame-src 'none'; ";
              set $csp "''${csp}object-src 'none'; ";
              set $csp "''${csp}base-uri 'none'; ";

              add_header Content-Security-Policy $csp;

              sub_filter 'NONCE_PLACEHOLDER' $nonce;
              sub_filter_once off;
            '';
          };
        })
      ];
    };
  };

  meta = {
    buildDocsInSandbox = false;
    maintainers = [ lib.maintainers.soyouzpanda ];
  };
}
