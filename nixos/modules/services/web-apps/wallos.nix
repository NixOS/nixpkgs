{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.wallos;

  webserver = config.services.nginx;

  phpPackage = cfg.phpPackage;

  cronJobs = [
    {
      name = "update-next-payment";
      script = "updatenextpayment";
      schedule = "*-*-* 01:00:00";
    }
    {
      name = "update-exchange-rates";
      script = "updateexchange";
      schedule = "*-*-* 02:00:00";
    }
    {
      name = "send-cancellation-notifications";
      script = "sendcancellationnotifications";
      schedule = "*-*-* 08:00:00";
    }
    {
      name = "send-notifications";
      script = "sendnotifications";
      schedule = "*-*-* 09:00:00";
    }
    {
      name = "send-verification-emails";
      script = "sendverificationemails";
      schedule = "*-*-* *:00/2:00";
    }
    {
      name = "send-reset-password-emails";
      script = "sendresetpasswordemails";
      schedule = "*-*-* *:00/2:00";
    }
    {
      name = "check-for-updates";
      script = "checkforupdates";
      schedule = "*-*-* 00/6:00:00";
    }
    {
      name = "store-total-yearly-cost";
      script = "storetotalyearlycost";
      schedule = "Mon *-*-* 01:30:00";
    }
    {
      name = "cleanup-reset-tokens";
      script = "cleanupresettokens";
      schedule = "*-*-* 03:00:00";
    }
    {
      name = "generate-recommendations-weekly";
      script = "generaterecommendations";
      args = [ "weekly" ];
      schedule = "Mon *-*-* 03:30:00";
      persistent = false;
    }
    {
      name = "generate-recommendations-monthly";
      script = "generaterecommendations";
      args = [ "monthly" ];
      schedule = "*-*-01 04:00:00";
      persistent = false;
    }
  ];

  documentRoot = "${cfg.package}/share/php/wallos";

  writableDirs = [
    {
      state = "db";
      root = "db";
    }
    {
      state = "tmp";
      root = ".tmp";
    }
    {
      state = "logos";
      root = "images/uploads/logos";
    }
  ];

  ownVhost = cfg.virtualHost != null || webserver.enable;
  webserverGroup = if ownVhost then webserver.group else cfg.group;
  webserverUser = if ownVhost then webserver.user else cfg.user;

  bindPairs = map (d: "${cfg.stateDir}/${d.state}:${documentRoot}/${d.root}") writableDirs;

  timezone = if config.time.timeZone == null then "UTC" else config.time.timeZone;

  environment = {
    TZ = timezone;
  }
  // lib.optionalAttrs (cfg.serverUrl != null) {
    WALLOS_SERVER_URL = cfg.serverUrl;
  }
  // cfg.extraEnv;

  commonServiceConfig = {
    Type = "oneshot";
    User = cfg.user;
    Group = cfg.group;
    WorkingDirectory = documentRoot;
    StateDirectory = lib.optional (lib.hasPrefix "/var/lib/" cfg.stateDir) (
      lib.removePrefix "/var/lib/" cfg.stateDir
    );
    BindPaths = bindPairs;
    ProtectSystem = "strict";
    PrivateTmp = true;
    PrivateDevices = true;
    NoNewPrivileges = true;
    TimeoutStartSec = 330;
    UMask = "0007";
  };
in
{
  meta.maintainers = with lib.maintainers; [ trbn1 ];

  options.services.wallos = {
    enable = lib.mkEnableOption "Wallos subscription tracker";

    package = lib.mkPackageOption pkgs "wallos" { };

    user = lib.mkOption {
      type = lib.types.str;
      default = "wallos";
      description = "User that runs Wallos.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "wallos";
      description = "Group of that user.";
    };

    stateDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/wallos";
      example = "/srv/wallos";
      description = "Directory with the SQLite database, logo uploads and staging files.";
    };

    pool = lib.mkOption {
      type = lib.types.str;
      default = "wallos";
      description = ''
        Name of the php-fpm pool. The module creates the pool when this
        option is `wallos` and gives it the writable bind mounts either way.
        To bring your own pool, name an existing entry of
        [](#opt-services.phpfpm.pools) here, set its `user` to
        [](#opt-services.wallos.user) and its `listen.group` to the
        webserver's group.
      '';
    };

    virtualHost = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "wallos";
      example = lib.literalExpression "null";
      description = ''
        Name of the nginx virtual host to create. Set this option to `null`
        to configure the vhost yourself in [](#opt-services.nginx.virtualHosts).
      '';
    };

    serverUrl = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "https://wallos.example.com";
      description = ''
        Base URL of this instance, passed as `WALLOS_SERVER_URL`. Wallos
        needs it for notification links and OIDC.
      '';
    };

    extraEnv = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = lib.literalExpression ''
        {
          WALLOS_SMTP_HOST = "smtp.example.com";
          WALLOS_SMTP_PORT = "465";
          WALLOS_SMTP_ENCRYPTION = "ssl";
          WALLOS_SMTP_FROM = "wallos@example.com";
          WALLOS_SMTP_PASSWORD_FILE = "/run/secrets/wallos-smtp-password";
        }
      '';
      description = ''
        Extra environment for the php-fpm pool and the Wallos timers.

        Wallos reads instance settings from the environment when the name
        starts with `WALLOS_` or `OIDC_`, such as `WALLOS_SMTP_HOST` or
        `OIDC_CLIENT_SECRET`. Keep secrets out of the Nix store: point a
        `_FILE` variable at a file, such as `WALLOS_SMTP_PASSWORD_FILE`.
        The `_FILE` variable wins over its plain counterpart.
      '';
    };

    timers.enable =
      lib.mkEnableOption "Wallos scheduled jobs for reminders, notifications and exchange rates"
      // {
        default = true;
      };

    phpPackage = lib.mkPackageOption pkgs "php" { };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.hasPrefix "/" cfg.stateDir;
        message = "`services.wallos.stateDir` must be an absolute path.";
      }
      {
        assertion = (config.services.phpfpm.pools.${cfg.pool}.user or cfg.user) == cfg.user;
        message = ''
          The php-fpm pool in `services.wallos.pool` does not run as
          `services.wallos.user`, so it cannot open the database or write to
          the uploaded logos.
        '';
      }
    ];

    services.phpfpm.pools = lib.mkIf (cfg.pool == "wallos") {
      wallos = {
        inherit (cfg) user;
        group = webserverGroup;
        inherit phpPackage;
        phpEnv = environment;
        phpOptions = {
          "date.timezone" = timezone;
          upload_max_filesize = "256M";
          post_max_size = "256M";
        };
        settings = lib.mapAttrs (_: lib.mkDefault) {
          "listen.owner" = webserverUser;
          "listen.group" = webserverGroup;
          "listen.mode" = if ownVhost then "0600" else "0660";
          "pm" = "dynamic";
          "pm.max_children" = 15;
          "pm.max_requests" = 500;
          "pm.start_servers" = 2;
          "pm.min_spare_servers" = 2;
          "pm.max_spare_servers" = 5;
          "catch_workers_output" = true;
          "php_admin_value[error_log]" = "stderr";
          "php_admin_flag[log_errors]" = true;
        };
      };
    };

    services.nginx = lib.mkIf (cfg.virtualHost != null) {
      enable = true;
      virtualHosts.${cfg.virtualHost} = {
        root = documentRoot;
        extraConfig = lib.mkDefault ''
          client_max_body_size 256M;
        '';
        locations =
          let
            fastcgi = ''
              include ${config.services.nginx.package}/conf/fastcgi.conf;
              fastcgi_pass unix:${config.services.phpfpm.pools.${cfg.pool}.socket};
            '';
            deny = priority: {
              inherit priority;
              extraConfig = ''
                deny all;
                return 403;
              '';
            };
          in
          {
            # denies must be before php handler
            "~ ^/db/" = deny 10;
            "~ \\.db$" = deny 15;
            "~* images/uploads/logos/.*\\.php$" = deny 20;
            "~ ^/\\.tmp/" = deny 30;
            "~* ^/includes/.*\\.php$" = deny 40;
            "~ \\.php$" = {
              priority = 50;
              extraConfig = fastcgi;
            };
            "~ ^/(endpoints|api)/ai/(generate_recommendations|translate_categories)\\.php$" = {
              priority = 45;
              extraConfig = ''
                ${fastcgi}
                fastcgi_read_timeout 330s;
              '';
            };
            "~ ^/api/admin/run_job\\.php$" = {
              priority = 45;
              extraConfig = ''
                ${fastcgi}
                fastcgi_read_timeout 330s;
              '';
            };
            "/" = {
              priority = 60;
              index = "index.php";
              tryFiles = "$uri $uri/ /index.php?$args";
            };
          };
      };
    };

    users.users.${cfg.user} = lib.mkIf (cfg.user == "wallos") {
      description = "Wallos service user";
      isSystemUser = true;
      group = cfg.group;
    };

    users.groups.${cfg.group} = lib.mkIf (cfg.group == "wallos") { };

    systemd.tmpfiles.settings."10-wallos" = {
      "${cfg.stateDir}".d = {
        mode = "0755";
        user = cfg.user;
        group = cfg.group;
      };
      "${cfg.stateDir}/db".d = {
        mode = "0750";
        user = cfg.user;
        group = webserverGroup;
      };
      "${cfg.stateDir}/tmp".d = {
        mode = "0750";
        user = cfg.user;
        group = webserverGroup;
      };
      "${cfg.stateDir}/logos".d = {
        mode = "2750";
        user = cfg.user;
        group = webserverGroup;
      };
      "${cfg.stateDir}/logos/avatars".d = {
        mode = "2750";
        user = cfg.user;
        group = webserverGroup;
      };
    };

    systemd.services =
      (lib.mapAttrs (_: lib.mkDefault) {
        wallos-init = {
          description = "Create the Wallos database and apply pending migrations";
          wantedBy = [ "multi-user.target" ];
          after = [ "systemd-tmpfiles-setup.service" ];
          serviceConfig = commonServiceConfig // {
            RemainAfterExit = true;
            PrivateNetwork = true;
          };
          restartTriggers = [ cfg.package ];
          inherit environment;
          script = ''
            ${phpPackage}/bin/php -d date.timezone=${timezone} endpoints/cronjobs/createdatabase.php
            ${phpPackage}/bin/php -d date.timezone=${timezone} endpoints/db/migrate.php
          '';
        };
      })
      // lib.mapAttrs (_: lib.mkDefault) (
        lib.listToAttrs (
          map (job: {
            name = "wallos-${job.name}";
            value = {
              description = "Wallos ${job.script} job";
              after = [
                "systemd-tmpfiles-setup.service"
                "wallos-init.service"
              ];
              wants = [ "wallos-init.service" ];
              serviceConfig = commonServiceConfig;
              script = "${phpPackage}/bin/php -d date.timezone=${timezone} endpoints/cronjobs/${job.script}.php ${
                lib.escapeShellArgs (job.args or [ ])
              }";
              inherit environment;
            };
          }) cronJobs
        )
      )
      // {
        "phpfpm-${cfg.pool}".serviceConfig.BindPaths = bindPairs;
      }
      // lib.optionalAttrs ownVhost {
        nginx.serviceConfig.BindReadOnlyPaths = bindPairs;
      };

    systemd.timers = lib.mkIf cfg.timers.enable (
      lib.listToAttrs (
        map (job: {
          name = "wallos-${job.name}";
          value = {
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = job.schedule;
              Persistent = job.persistent or true;
            };
          };
        }) cronJobs
      )
    );
  };
}
