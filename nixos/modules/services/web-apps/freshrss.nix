{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.services.freshrss;
  webserver = config.services.${cfg.webserver};

  extension-env = pkgs.buildEnv {
    name = "freshrss-extensions";
    paths = cfg.extensions;
  };
  env-vars = {
    DATA_PATH = cfg.dataDir;
  }
  // lib.optionalAttrs (cfg.extensions != [ ]) {
    THIRDPARTY_EXTENSIONS_PATH = "${extension-env}/share/freshrss/extensions";
  }
  // lib.optionalAttrs (cfg.internalHostAllowlist != [ ]) {
    INTERNAL_HOST_ALLOWLIST = concatStringsSep " " cfg.internalHostAllowlist;
  };
in
{
  meta.maintainers = with maintainers; [
    stunkymonkey
    mattchrist
  ];

  options.services.freshrss = {
    enable = mkEnableOption "FreshRSS RSS aggregator and reader with php-fpm backend";

    package = mkPackageOption pkgs "freshrss" { };

    extensions = mkOption {
      type = types.listOf types.package;
      default = [ ];
      defaultText = literalExpression "[]";
      example = literalExpression ''
        with freshrss-extensions; [
          youtube
        ] ++ [
          (freshrss-extensions.buildFreshRssExtension {
            FreshRssExtUniqueId = "ReadingTime";
            pname = "reading-time";
            version = "1.5";
            src = pkgs.fetchFromGitLab {
              domain = "framagit.org";
              owner = "Lapineige";
              repo = "FreshRSS_Extension-ReadingTime";
              rev = "fb6e9e944ef6c5299fa56ffddbe04c41e5a34ebf";
             hash = "sha256-C5cRfaphx4Qz2xg2z+v5qRji8WVSIpvzMbethTdSqsk=";
           };
          })
        ]
      '';
      description = "Additional extensions to be used.";
    };

    internalHostAllowlist = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "rss-bridge.lan:80"
        "192.168.1.0/24"
        "127.0.0.1:8080"
      ];
      description = ''
        Hosts on local and private networks that FreshRSS fetches feeds from.

        FreshRSS blocks requests to local and private networks, such as `127.0.0.1`, by default.
        Each entry is a `host:port` pair, a network in CIDR notation
        (`0.0.0.0/0` for any IPv4, `::/0` for any IPv6 address) or `*` for all hosts (unsafe).

        This list overrides the allowlist set in the web UI.
      '';
    };

    defaultUser = mkOption {
      type = types.str;
      default = "admin";
      description = "Default username for FreshRSS.";
      example = "eva";
    };

    passwordFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Password for the defaultUser for FreshRSS.";
      example = "/run/secrets/freshrss";
    };

    baseUrl = mkOption {
      type = types.str;
      description = "Default URL for FreshRSS.";
      example = "https://freshrss.example.com";
    };

    language = mkOption {
      type = types.str;
      default = "en";
      description = "Default language for FreshRSS.";
      example = "de";
    };

    database = {
      type = mkOption {
        type = types.enum [
          "sqlite"
          "pgsql"
          "mysql"
        ];
        default = "sqlite";
        description = "Database type.";
        example = "pgsql";
      };

      host = mkOption {
        type = types.nullOr types.str;
        default = "localhost";
        description = "Database host for FreshRSS.";
      };

      port = mkOption {
        type = types.nullOr types.port;
        default = null;
        description = "Database port for FreshRSS.";
        example = 3306;
      };

      user = mkOption {
        type = types.nullOr types.str;
        default = "freshrss";
        description = "Database user for FreshRSS.";
      };

      passFile = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = "Database password file for FreshRSS.";
        example = "/run/secrets/freshrss";
      };

      name = mkOption {
        type = types.nullOr types.str;
        default = "freshrss";
        description = "Database name for FreshRSS.";
      };

      tableprefix = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Database table prefix for FreshRSS.";
        example = "freshrss";
      };
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/freshrss";
      description = "Default data folder for FreshRSS.";
      example = "/mnt/freshrss";
    };

    webserver = mkOption {
      type = types.enum [
        "nginx"
        "caddy"
        "httpd"
      ];
      default = "nginx";
      description = ''
        Whether to use nginx, caddy or Apache httpd for virtual host management.

        Further nginx configuration can be done by adapting `services.nginx.virtualHosts.<name>`.
        See [](#opt-services.nginx.virtualHosts) for further information.

        Further caddy configuration can be done by adapting `services.caddy.virtualHosts.<name>`.
        See [](#opt-services.caddy.virtualHosts) for further information.

        Further Apache configuration can be done by adapting `services.httpd.virtualHosts.<name>`.
        See [](#opt-services.httpd.virtualHosts) for further information.
      '';
    };
    virtualHost = mkOption {
      type = types.str;
      default = "freshrss";
      description = ''
        Name of the caddy/nginx virtualhost to use and setup.
      '';
    };

    pool = mkOption {
      type = types.nullOr types.str;
      default = "freshrss";
      description = ''
        Name of the php-fpm pool to use and setup. If not specified, a pool will be created
        with default values.
      '';
    };

    user = mkOption {
      type = types.str;
      default = "freshrss";
      description = "User under which FreshRSS runs.";
    };

    authType = mkOption {
      type = types.enum [
        "form"
        "http_auth"
        "none"
        "oidc"
      ];
      default = "form";
      description = "Authentication type for FreshRSS.";
    };

    api.enable = mkEnableOption "API access for mobile apps and third-party clients (Google Reader API and Fever API). Users must set individual API passwords in their profile settings";

    oidc = {
      issuer = mkOption {
        type = types.str;
        description = "OIDC issuer URL.";
      };

      clientId = mkOption {
        type = types.str;
        default = "freshrss";
        description = "OIDC client ID.";
      };

      clientSecretFile = mkOption {
        type = types.path;
        description = "File containing the OIDC client secret.";
      };

      cryptoPassphraseFile = mkOption {
        type = types.path;
        description = "File containing the OIDC encryption passphrase.";
      };

      remoteUserClaim = mkOption {
        type = types.str;
        default = "preferred_username";
        description = "OIDC claim used as the FreshRSS username.";
      };

      scopes = mkOption {
        type = types.listOf types.str;
        default = [
          "openid"
          "profile"
        ];
        description = "OIDC scopes requested from the identity provider.";
      };

      trustForwardedHeaders = mkEnableOption ''
        trusting the X-Forwarded-Host and X-Forwarded-Proto headers for OIDC.
        Enable only when FreshRSS is exclusively accessible through a trusted
        reverse proxy that sets these headers
      '';
    };
  };

  config =
    let
      defaultServiceConfig = {
        ReadWritePaths = "${cfg.dataDir}";
        DeviceAllow = "";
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
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@resources"
          "~@privileged"
        ];
        UMask = "0007";
        Type = "oneshot";
        User = cfg.user;
        Group = config.users.users.${cfg.user}.group;
        StateDirectory = "freshrss";
        WorkingDirectory = cfg.package;
      };
    in
    mkIf cfg.enable {
      services.freshrss.webserver = mkIf (cfg.authType == "oidc") (mkDefault "httpd");

      assertions = [
        {
          assertion = cfg.authType != "form" || cfg.passwordFile != null;
          message = ''`passwordFile` must be supplied when using "form" authentication!'';
        }
        {
          assertion = cfg.authType != "oidc" || cfg.webserver == "httpd";
          message = ''FreshRSS OIDC authentication requires services.freshrss.webserver = "httpd".'';
        }
      ];

      # Set up a Caddy virtual host.
      services.caddy = mkIf (cfg.webserver == "caddy") {
        enable = true;
        virtualHosts.${cfg.virtualHost}.extraConfig = ''
          root * ${config.services.freshrss.package}/p
          php_fastcgi unix/${config.services.phpfpm.pools.freshrss.socket} {
            env FRESHRSS_DATA_PATH ${config.services.freshrss.dataDir}
          }
          file_server
        '';
      };

      # Set up a Nginx virtual host.
      services.nginx = mkIf (cfg.webserver == "nginx") {
        enable = true;
        virtualHosts.${cfg.virtualHost} = {
          root = "${cfg.package}/p";

          # php files handling
          # this regex is mandatory because of the API
          locations."~ ^.+?\\.php(/.*)?$".extraConfig = ''
            fastcgi_pass unix:${config.services.phpfpm.pools.${cfg.pool}.socket};
            fastcgi_split_path_info ^(.+\.php)(/.*)$;
            # By default, the variable PATH_INFO is not set under PHP-FPM
            # But FreshRSS API greader.php need it. If you have a “Bad Request” error, double check this var!
            # NOTE: the separate $path_info variable is required. For more details, see:
            # https://trac.nginx.org/nginx/ticket/321
            set $path_info $fastcgi_path_info;
            fastcgi_param PATH_INFO $path_info;
            include ${pkgs.nginx}/conf/fastcgi_params;
            include ${pkgs.nginx}/conf/fastcgi.conf;
          '';

          locations."/" = {
            tryFiles = "$uri $uri/ index.php";
            index = "index.php index.html index.htm";
          };
        };
      };

      # Set up a Apache httpd virtual host
      services.httpd = mkIf (cfg.webserver == "httpd") {
        enable = true;
        extraModules = [
          "proxy_fcgi"
        ]
        ++ optional (cfg.authType == "oidc") {
          name = "auth_openidc";
          path = "${pkgs.apacheHttpdPackages.mod_auth_openidc}/modules/mod_auth_openidc.so";
        };

        virtualHosts.${cfg.virtualHost} = {
          documentRoot = "${cfg.package}/p";
          extraConfig = ''
            AllowEncodedSlashes On
            DirectoryIndex index.php

            <Directory "${cfg.package}/p">
              Options FollowSymLinks
              Require all granted
              Include "${cfg.package}/p/.htaccess"

              <FilesMatch "\.php$">
                SetHandler "proxy:unix:${config.services.phpfpm.pools.${cfg.pool}.socket}|fcgi://localhost/"
              </FilesMatch>
            </Directory>

            <Directory "${cfg.package}/p/api">
              Include "${cfg.package}/p/api/.htaccess"
            </Directory>

            <Directory "${cfg.package}/p/i">
              ExpiresActive Off
              ${optionalString (cfg.authType == "oidc") ''
                AuthType openid-connect
                Require valid-user
              ''}
              IncludeOptional "${cfg.package}/p/i/.htaccess"
            </Directory>

            <Directory "${cfg.package}/p/themes">
              Include "${cfg.package}/p/themes/.htaccess"
            </Directory>
          ''
          + optionalString (cfg.authType == "oidc") ''
            OIDCProviderMetadataURL "${removeSuffix "/" cfg.oidc.issuer}/.well-known/openid-configuration"
            OIDCClientID "${cfg.oidc.clientId}"
            OIDCClientSecret "exec:${pkgs.coreutils}/bin/cat /run/credentials/httpd.service/freshrss-oidc-client-secret"
            OIDCCryptoPassphrase "exec:${pkgs.coreutils}/bin/cat /run/credentials/httpd.service/freshrss-oidc-crypto"
            OIDCRedirectURI /i/oidc/
            OIDCDefaultURL /i/
            OIDCRemoteUserClaim "${cfg.oidc.remoteUserClaim}"
            OIDCScope "${concatStringsSep " " cfg.oidc.scopes}"
            ${optionalString cfg.oidc.trustForwardedHeaders ''
              OIDCXForwardedHeaders X-Forwarded-Host X-Forwarded-Proto
            ''}
          '';
        };
      };

      systemd.services.httpd = mkIf (cfg.authType == "oidc") {
        serviceConfig.LoadCredential = [
          "freshrss-oidc-client-secret:${cfg.oidc.clientSecretFile}"
          "freshrss-oidc-crypto:${cfg.oidc.cryptoPassphraseFile}"
        ];
      };

      # Set up phpfpm pool
      services.phpfpm.pools = mkIf (cfg.pool != null) {
        ${cfg.pool} = {
          user = "freshrss";
          settings = {
            "listen.owner" = webserver.user;
            "listen.group" = webserver.group;
            "listen.mode" = "0600";
            "pm" = "dynamic";
            "pm.max_children" = 32;
            "pm.max_requests" = 500;
            "pm.start_servers" = 2;
            "pm.min_spare_servers" = 2;
            "pm.max_spare_servers" = 5;
            "catch_workers_output" = true;
          };
          phpEnv = env-vars;
        };
      };

      users.users."${cfg.user}" = {
        description = "FreshRSS service user";
        isSystemUser = true;
        group = "${cfg.user}";
        home = cfg.dataDir;
      };
      users.groups."${cfg.user}" = { };

      systemd.tmpfiles.settings."10-freshrss".${cfg.dataDir}.d = {
        inherit (cfg) user;
        group = config.users.users.${cfg.user}.group;
      };

      systemd.services.freshrss-config =
        let
          settingsFlags = concatStringsSep " \\\n    " (
            mapAttrsToList (k: v: "${k} ${toString v}") {
              "--default-user" = ''"${cfg.defaultUser}"'';
              "--auth-type" = ''"${if cfg.authType == "oidc" then "http_auth" else cfg.authType}"'';
              "--base-url" = ''"${cfg.baseUrl}"'';
              "--language" = ''"${cfg.language}"'';
              "--db-type" = ''"${cfg.database.type}"'';
              ${if cfg.api.enable then "--api-enabled" else null} = "";
              # The following attributes are optional depending on the type of
              # database.  Those that evaluate to null on the left hand side
              # will be omitted.
              ${if cfg.database.name != null then "--db-base" else null} = ''"${cfg.database.name}"'';
              ${if cfg.database.passFile != null then "--db-password" else null} =
                ''"$(cat ${cfg.database.passFile})"'';
              ${if cfg.database.user != null then "--db-user" else null} = ''"${cfg.database.user}"'';
              ${if cfg.database.tableprefix != null then "--db-prefix" else null} =
                ''"${cfg.database.tableprefix}"'';
              # hostname:port e.g. "localhost:5432"
              ${if cfg.database.host != null && cfg.database.port != null then "--db-host" else null} =
                ''"${cfg.database.host}:${toString cfg.database.port}"'';
              # socket path e.g. "/run/postgresql"
              ${if cfg.database.host != null && cfg.database.port == null then "--db-host" else null} =
                ''"${cfg.database.host}"'';
            }
          );
        in
        {
          description = "Set up the state directory for FreshRSS before use";
          wantedBy = [ "multi-user.target" ];
          serviceConfig = defaultServiceConfig // {
            RemainAfterExit = true;
          };
          restartIfChanged = true;
          environment = env-vars;

          script =
            let
              isUserAuth = cfg.authType == "form" || cfg.authType == "none";

              userScriptArgs = "--user ${cfg.defaultUser} ${
                optionalString (cfg.authType == "form") ''--password "$(cat ${cfg.passwordFile})"''
              }";
              mkUserScript = name: optionalString isUserAuth "./cli/${name}.php ${userScriptArgs}";

              updateUserScript = mkUserScript "update-user";
              createUserScript = mkUserScript "create-user";
            in
            ''
              # do installation or reconfigure
              if test -f ${cfg.dataDir}/config.php; then
                # reconfigure with settings
                ./cli/reconfigure.php ${settingsFlags}
                ${updateUserScript}
              else
                # check correct folders in data folder
                ./cli/prepare.php
                # install with settings
                ./cli/do-install.php ${settingsFlags}
                ${createUserScript}
              fi
            '';
        };

      systemd.services.freshrss-updater = {
        description = "FreshRSS feed updater";
        after = [ "freshrss-config.service" ];
        startAt = "*:0/5";
        environment = env-vars;
        serviceConfig = defaultServiceConfig // {
          ExecStart = "${cfg.package}/app/actualize_script.php";
        };
      };
    };
}
