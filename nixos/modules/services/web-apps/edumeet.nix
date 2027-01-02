{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.edumeet;
  settingsFormat = pkgs.formats.json { };

  stateDir = "/var/lib/edumeet";
  generatedMediaSecret = "${stateDir}/media-secret";
  generatedCert = "${stateDir}/media-node-cert.pem";
  generatedKey = "${stateDir}/media-node-key.pem";
  generatedJwtPrivateKey = "${stateDir}/mgmt-jwt-private.pem";
  generatedJwtPublicKey = "${stateDir}/mgmt-jwt-public.pem";
  generatedAdminPassword = "${stateDir}/mgmt-admin-password";

  mediaSecretPath = if cfg.mediaSecretFile != null then cfg.mediaSecretFile else generatedMediaSecret;
  mediaNodeCertPath =
    if cfg.mediaNode.certFile != null then cfg.mediaNode.certFile else generatedCert;
  mediaNodeKeyPath = if cfg.mediaNode.keyFile != null then cfg.mediaNode.keyFile else generatedKey;
  jwtPrivateKeyPath =
    if cfg.managementServer.jwtPrivateKeyFile != null then
      cfg.managementServer.jwtPrivateKeyFile
    else
      generatedJwtPrivateKey;
  jwtPublicKeyPath =
    if cfg.managementServer.jwtPublicKeyFile != null then
      cfg.managementServer.jwtPublicKeyFile
    else
      generatedJwtPublicKey;
  adminPasswordPath =
    if cfg.managementServer.adminPasswordFile != null then
      cfg.managementServer.adminPasswordFile
    else
      generatedAdminPassword;

  clientConfig = lib.recursiveUpdate (
    {
      loginEnabled = cfg.managementServer.enable;
      productionPort = 443;
    }
    // lib.optionalAttrs cfg.managementServer.enable {
      managementUrl = "https://${cfg.hostName}/mgmt";
    }
  ) cfg.client.settings;

  clientConfigFile = pkgs.writeText "edumeet-client-config.js" ''
    var config = ${builtins.toJSON clientConfig};
  '';

  defaultRoomConfig = {
    liveReload = false;
    listenHost = cfg.roomServer.listenAddress;
    listenPort = toString cfg.roomServer.port;
    defaultRoomSettings = {
      defaultRole = {
        name = "Default";
        description = "Default role";
        permissions = [
          { name = "SEND_CHAT"; }
          { name = "SHARE_AUDIO"; }
          { name = "SHARE_VIDEO"; }
          { name = "SHARE_SCREEN"; }
          { name = "SHARE_EXTRA_VIDEO"; }
          { name = "SHARE_FILE"; }
          { name = "CHANGE_ROOM"; }
        ];
      };
      locked = false;
    };
    mediaNodes = lib.optionals cfg.mediaNode.enable [
      {
        hostname = cfg.mediaNode.listenAddress;
        port = cfg.mediaNode.port;
        secret = "";
        ca = mediaNodeCertPath;
        latitude = cfg.mediaNode.latitude;
        longitude = cfg.mediaNode.longitude;
      }
    ];
  }
  // lib.optionalAttrs cfg.managementServer.enable {
    managementService = {
      host = "http://${cfg.managementServer.listenAddress}:${toString cfg.managementServer.port}";
      jwtPublicKeys = [ ];
    };
  };

  baseRoomConfigFile = settingsFormat.generate "edumeet-room-server-config.json" (
    lib.recursiveUpdate defaultRoomConfig cfg.roomServer.settings
  );

  defaultManagementConfig = {
    host = cfg.managementServer.listenAddress;
    port = cfg.managementServer.port;
    public = "${cfg.managementServer.package}/lib/edumeet-management-server/public";
    origins = [
      "https://${cfg.hostName}"
      "http://${cfg.hostName}"
    ];
    paginate = {
      default = 100;
      max = 1000;
    };
    postgresql = {
      client = "pg";
    }
    // lib.optionalAttrs cfg.managementServer.database.createLocally {
      connection = {
        host = "/run/postgresql";
        database = "edumeet";
        user = "edumeet";
      };
    };
    authentication = {
      entity = "user";
      service = "users";
      secret = "";
      authStrategies = [
        "jwt"
        "local"
        "oauth"
      ];
      jwtOptions = {
        header = {
          typ = "access";
        };
        audience = "https://${cfg.hostName}/";
        algorithm = "RS256";
        expiresIn = "1d";
      };
      local = {
        usernameField = "email";
        passwordField = "password";
      };
      oauth = {
        defaults = {
          state = true;
          nonce = true;
          origin = "https://${cfg.hostName}/mgmt";
        };
        tenant = {
          oauth = 2;
        };
      };
    };
  };

  baseManagementConfigFile = settingsFormat.generate "edumeet-management-server-config.json" (
    lib.recursiveUpdate defaultManagementConfig cfg.managementServer.settings
  );

  hardenedServiceConfig = {
    User = "edumeet";
    Group = "edumeet";
    Restart = "on-failure";
    RestartSec = "5s";
    PrivateTmp = true;
    NoNewPrivileges = true;
    ProtectSystem = "strict";
    ProtectHome = true;
    ProtectKernelTunables = true;
    ProtectKernelModules = true;
    ProtectControlGroups = true;
    RestrictSUIDSGID = true;
    LockPersonality = true;
  };
in
{
  options.services.edumeet = {
    enable = lib.mkEnableOption "eduMEET WebRTC meeting service";

    hostName = lib.mkOption {
      type = lib.types.str;
      example = "meet.example.org";
      description = ''
        FQDN of the eduMEET instance.
      '';
    };

    openFirewall = lib.mkEnableOption "opening the eduMEET media node WebRTC port range in the firewall";

    mediaSecretFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Path to a file containing the shared secret between the room server and
        media node. When `null`, a random secret is generated on first start in
        {file}`/var/lib/edumeet/media-secret`.
      '';
    };

    client = {
      package = lib.mkPackageOption pkgs "edumeet-client" { };

      settings = lib.mkOption {
        type = settingsFormat.type;
        default = { };
        example = lib.literalExpression ''
          {
            title = "eduMEET";
            simulcast = true;
          }
        '';
        description = ''
          Settings written to `var config = ...;` in {file}`/config/config.js`
          when {option}`services.edumeet.nginx.enable` is enabled.
        '';
      };
    };

    roomServer = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to enable the eduMEET room signaling server.";
      };

      package = lib.mkPackageOption pkgs "edumeet-room-server" { };

      listenAddress = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "IP address on which the room server listens.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8443;
        description = "Port on which the room server listens.";
      };

      settings = lib.mkOption {
        type = settingsFormat.type;
        default = { };
        description = ''
          Additional configuration merged into the room server's {file}`config.json`.
        '';
      };
    };

    mediaNode = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to enable the eduMEET media node SFU service.";
      };

      package = lib.mkPackageOption pkgs "edumeet-media-node" { };

      listenAddress = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "IP address on which the media node HTTPS control socket listens.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3000;
        description = "Port on which the media node HTTPS control socket listens.";
      };

      ip = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = ''
          IPv4 address used by mediasoup to bind WebRTC transports.
        '';
      };

      announcedIp = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          Public IPv4 address announced to WebRTC clients when behind NAT.
        '';
      };

      rtcMinPort = lib.mkOption {
        type = lib.types.port;
        default = 40000;
        description = "Lower bound of the mediasoup WebRTC UDP/TCP port range.";
      };

      rtcMaxPort = lib.mkOption {
        type = lib.types.port;
        default = 40249;
        description = "Upper bound of the mediasoup WebRTC UDP/TCP port range.";
      };

      latitude = lib.mkOption {
        type = lib.types.float;
        default = 0.0;
        description = "Media node geographic latitude advertised to the room server.";
      };

      longitude = lib.mkOption {
        type = lib.types.float;
        default = 0.0;
        description = "Media node geographic longitude advertised to the room server.";
      };

      certFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to the TLS certificate file for the media node control socket.
          When `null`, a self-signed certificate is generated on first start.
        '';
      };

      keyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to the TLS private key file for the media node control socket.
          Must be set whenever {option}`services.edumeet.mediaNode.certFile` is set.
        '';
      };

      extraArgs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra command-line arguments passed to `edumeet-media-node`.";
      };
    };

    managementServer = {
      enable = lib.mkEnableOption "eduMEET management server";

      package = lib.mkPackageOption pkgs "edumeet-management-server" { };

      listenAddress = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "IP address on which the management server listens.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3030;
        description = "Port on which the management server listens.";
      };

      database = {
        createLocally = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = ''
            Whether to configure a local PostgreSQL database automatically.
          '';
        };

        connectionFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = ''
            Path to a file containing a PostgreSQL connection URI when
            {option}`services.edumeet.managementServer.database.createLocally` is false.
          '';
        };
      };

      jwtPrivateKeyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to a PKCS#8 RSA private key PEM used by the management server to
          sign JWTs. When `null`, an RS256 keypair is generated on first start.
        '';
      };

      jwtPublicKeyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to the RSA public key PEM matching
          {option}`services.edumeet.managementServer.jwtPrivateKeyFile`.
        '';
      };

      adminUsername = lib.mkOption {
        type = lib.types.str;
        default = "edumeet-admin@localhost";
        description = ''
          Management server local account used by the room server to query managed rooms and tenants.
        '';
      };

      adminPasswordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to a file containing the password for
          {option}`services.edumeet.managementServer.adminUsername`.
          When `null`, a random password is generated on first start in
          {file}`/var/lib/edumeet/mgmt-admin-password` and applied via `edumeet-management-set-password`.
        '';
      };

      settings = lib.mkOption {
        type = settingsFormat.type;
        default = { };
        description = ''
          Additional configuration merged into the management server's {file}`default.json`.
        '';
      };
    };

    nginx = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to configure an nginx virtual host for {option}`services.edumeet.hostName`.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = (cfg.mediaNode.certFile == null) == (cfg.mediaNode.keyFile == null);
        message = "services.edumeet.mediaNode.certFile and keyFile must either both be set or both be null.";
      }
      {
        assertion =
          !cfg.managementServer.enable
          || (
            (cfg.managementServer.jwtPrivateKeyFile == null) == (cfg.managementServer.jwtPublicKeyFile == null)
          );
        message = "services.edumeet.managementServer.jwtPrivateKeyFile and jwtPublicKeyFile must either both be set or both be null.";
      }
      {
        assertion =
          !cfg.managementServer.enable
          || cfg.managementServer.database.createLocally
          || cfg.managementServer.database.connectionFile != null
          || (cfg.managementServer.settings ? postgresql);
        message = "services.edumeet.managementServer needs database.createLocally = true, database.connectionFile, or settings.postgresql configured.";
      }
    ];

    users.users.edumeet = {
      isSystemUser = true;
      group = "edumeet";
    };
    users.groups.edumeet = { };

    services.postgresql =
      lib.mkIf (cfg.managementServer.enable && cfg.managementServer.database.createLocally)
        {
          enable = true;
          ensureUsers = [
            {
              name = "edumeet";
              ensureDBOwnership = true;
            }
          ];
          ensureDatabases = [ "edumeet" ];
        };

    systemd.services.edumeet-setup = {
      description = "eduMEET key and secret initialization";
      wantedBy = [ "multi-user.target" ];
      path = [ pkgs.openssl ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        StateDirectory = "edumeet";
        StateDirectoryMode = "0750";
        User = "root";
        Group = "edumeet";
      };
      script = ''
        install -d -m 0750 -o root -g edumeet ${stateDir}
        ${lib.optionalString (cfg.mediaSecretFile == null) ''
          if [ ! -s ${generatedMediaSecret} ]; then
            umask 027
            openssl rand -hex 32 > ${generatedMediaSecret}
            chown root:edumeet ${generatedMediaSecret}
            chmod 0640 ${generatedMediaSecret}
          fi
        ''}
        ${lib.optionalString (cfg.mediaNode.enable && cfg.mediaNode.certFile == null) ''
          if [ ! -s ${generatedCert} ] || [ ! -s ${generatedKey} ]; then
            umask 027
            openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
              -keyout ${generatedKey} \
              -out ${generatedCert} \
              -subj "/CN=${cfg.mediaNode.ip}" \
              -addext "subjectAltName=IP:${cfg.mediaNode.ip},IP:127.0.0.1,DNS:localhost"
            chown root:edumeet ${generatedKey} ${generatedCert}
            chmod 0640 ${generatedKey}
            chmod 0644 ${generatedCert}
          fi
        ''}
        ${lib.optionalString (cfg.managementServer.enable && cfg.managementServer.jwtPrivateKeyFile == null)
          ''
            if [ ! -s ${generatedJwtPrivateKey} ] || [ ! -s ${generatedJwtPublicKey} ]; then
              umask 027
              openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out ${generatedJwtPrivateKey}
              openssl pkey -in ${generatedJwtPrivateKey} -pubout -out ${generatedJwtPublicKey}
              chown root:edumeet ${generatedJwtPrivateKey} ${generatedJwtPublicKey}
              chmod 0640 ${generatedJwtPrivateKey}
              chmod 0644 ${generatedJwtPublicKey}
            fi
          ''
        }
        ${lib.optionalString (cfg.managementServer.enable && cfg.managementServer.adminPasswordFile == null)
          ''
            if [ ! -s ${generatedAdminPassword} ]; then
              umask 027
              openssl rand -hex 24 | tr -d '\n' > ${generatedAdminPassword}
              chown root:edumeet ${generatedAdminPassword}
              chmod 0640 ${generatedAdminPassword}
            fi
          ''
        }
      '';
    };

    systemd.services.edumeet-media-node = lib.mkIf cfg.mediaNode.enable {
      description = "eduMEET media node";
      wantedBy = [ "multi-user.target" ];
      after = [
        "network.target"
        "edumeet-setup.service"
      ];
      requires = [ "edumeet-setup.service" ];
      serviceConfig = hardenedServiceConfig // {
        LoadCredential = [
          "media-secret:${mediaSecretPath}"
          "media-node-cert:${mediaNodeCertPath}"
          "media-node-key:${mediaNodeKeyPath}"
        ];
      };
      script = ''
        export MEDIA_SECRET
        MEDIA_SECRET="$(<"$CREDENTIALS_DIRECTORY/media-secret")"
        exec ${lib.getExe cfg.mediaNode.package} \
          --listenHost ${lib.escapeShellArg cfg.mediaNode.listenAddress} \
          --listenPort ${toString cfg.mediaNode.port} \
          --ip ${lib.escapeShellArg cfg.mediaNode.ip} \
          ${
            lib.optionalString (
              cfg.mediaNode.announcedIp != null
            ) "--announcedIp ${lib.escapeShellArg cfg.mediaNode.announcedIp}"
          } \
          --rtcMinPort ${toString cfg.mediaNode.rtcMinPort} \
          --rtcMaxPort ${toString cfg.mediaNode.rtcMaxPort} \
          --cert "$CREDENTIALS_DIRECTORY/media-node-cert" \
          --key "$CREDENTIALS_DIRECTORY/media-node-key" \
          ${lib.escapeShellArgs cfg.mediaNode.extraArgs}
      '';
    };

    systemd.services.edumeet-management-server = lib.mkIf cfg.managementServer.enable {
      description = "eduMEET management server";
      wantedBy = [ "multi-user.target" ];
      after = [
        "network.target"
        "edumeet-setup.service"
      ]
      ++ lib.optionals cfg.managementServer.database.createLocally [ "postgresql.target" ];
      requires = [
        "edumeet-setup.service"
      ]
      ++ lib.optionals cfg.managementServer.database.createLocally [ "postgresql.target" ];
      path = [ pkgs.jq ];
      environment = {
        NODE_CONFIG_DIR = "/run/edumeet-management-server";
        NODE_TLS_REJECT_UNAUTHORIZED = "1";
        MGMT_URL = "https://${cfg.hostName}/mgmt";
      };
      serviceConfig = hardenedServiceConfig // {
        ExecStart = lib.getExe cfg.managementServer.package;
        RuntimeDirectory = "edumeet-management-server";
        RuntimeDirectoryMode = "0700";
        StateDirectory = "edumeet-management-server";
        StateDirectoryMode = "0700";
        ReadWritePaths = lib.optional cfg.managementServer.database.createLocally "/run/postgresql";
        LoadCredential = [
          "jwt-private-key:${jwtPrivateKeyPath}"
          "mgmt-admin-password:${adminPasswordPath}"
        ]
        ++ lib.optionals (cfg.managementServer.database.connectionFile != null) [
          "db-connection:${cfg.managementServer.database.connectionFile}"
        ];
      };
      preStart = ''
        tmp="$(mktemp)"
        jq --rawfile secret "$CREDENTIALS_DIRECTORY/jwt-private-key" \
          '.authentication.secret = $secret' \
          ${baseManagementConfigFile} > "$tmp"
        ${lib.optionalString (cfg.managementServer.database.connectionFile != null) ''
          jq --rawfile conn "$CREDENTIALS_DIRECTORY/db-connection" \
            '.postgresql.connection = ($conn | rtrimstr("\n"))' \
            "$tmp" > "$tmp.db"
          mv "$tmp.db" "$tmp"
        ''}
        mv "$tmp" /run/edumeet-management-server/default.json
        chmod 0600 /run/edumeet-management-server/default.json
        ${lib.getExe' cfg.managementServer.package "edumeet-management-migrate"}
        pw_hash="$(sha256sum "$CREDENTIALS_DIRECTORY/mgmt-admin-password" | cut -d' ' -f1)"
        marker="/var/lib/edumeet-management-server/.admin-password-sha256"
        if [ ! -e "$marker" ] || [ "$(cat "$marker")" != "$pw_hash" ]; then
          printf '%s\n' "$(tr -d '\n' < "$CREDENTIALS_DIRECTORY/mgmt-admin-password")" | \
            ${lib.getExe' cfg.managementServer.package "edumeet-management-set-password"} ${lib.escapeShellArg cfg.managementServer.adminUsername}
          printf '%s\n' "$pw_hash" > "$marker"
        fi
      '';
    };

    systemd.services.edumeet-room-server = lib.mkIf cfg.roomServer.enable {
      description = "eduMEET room server";
      wantedBy = [ "multi-user.target" ];
      after = [
        "network.target"
        "edumeet-setup.service"
      ]
      ++ lib.optional cfg.mediaNode.enable "edumeet-media-node.service"
      ++ lib.optional cfg.managementServer.enable "edumeet-management-server.service";
      requires = [ "edumeet-setup.service" ];
      path = [ pkgs.jq ];
      environment = {
        CONFIG_FILE = "/run/edumeet-room-server/config.json";
        NODE_TLS_REJECT_UNAUTHORIZED = "1";
      };
      serviceConfig = hardenedServiceConfig // {
        RuntimeDirectory = "edumeet-room-server";
        RuntimeDirectoryMode = "0700";
        LoadCredential =
          lib.optionals cfg.mediaNode.enable [ "media-secret:${mediaSecretPath}" ]
          ++ lib.optionals cfg.managementServer.enable [
            "jwt-public-key:${jwtPublicKeyPath}"
            "mgmt-admin-password:${adminPasswordPath}"
          ];
      };
      preStart = ''
        cp ${baseRoomConfigFile} /run/edumeet-room-server/config.json
        chmod 0600 /run/edumeet-room-server/config.json
        ${lib.optionalString cfg.mediaNode.enable ''
          tmp="$(mktemp)"
          jq --rawfile secret "$CREDENTIALS_DIRECTORY/media-secret" \
            '.mediaNodes[0].secret = ($secret | rtrimstr("\n"))' \
            /run/edumeet-room-server/config.json > "$tmp"
          mv "$tmp" /run/edumeet-room-server/config.json
        ''}
        ${lib.optionalString cfg.managementServer.enable ''
          tmp="$(mktemp)"
          jq --rawfile pub "$CREDENTIALS_DIRECTORY/jwt-public-key" \
            '.managementService.jwtPublicKeys = [$pub]' \
            /run/edumeet-room-server/config.json > "$tmp"
          mv "$tmp" /run/edumeet-room-server/config.json
        ''}
      '';
      script = ''
        ${lib.optionalString cfg.managementServer.enable ''
          export MANAGEMENT_USERNAME=${lib.escapeShellArg cfg.managementServer.adminUsername}
          export MANAGEMENT_PASSWORD
          MANAGEMENT_PASSWORD="$(tr -d '\n' < "$CREDENTIALS_DIRECTORY/mgmt-admin-password")"
        ''}
        exec ${lib.getExe cfg.roomServer.package}
      '';
    };

    networking.firewall = lib.mkIf (cfg.openFirewall && cfg.mediaNode.enable) {
      allowedTCPPortRanges = [
        {
          from = cfg.mediaNode.rtcMinPort;
          to = cfg.mediaNode.rtcMaxPort;
        }
      ];
      allowedUDPPortRanges = [
        {
          from = cfg.mediaNode.rtcMinPort;
          to = cfg.mediaNode.rtcMaxPort;
        }
      ];
    };

    services.nginx = lib.mkIf cfg.nginx.enable {
      enable = lib.mkDefault true;
      virtualHosts.${cfg.hostName} = {
        root = cfg.client.package;

        locations = {
          "= /config/config.js" = {
            alias = clientConfigFile;
            extraConfig = ''
              add_header Cache-Control "no-store";
            '';
          };

          "= /index.html" = {
            extraConfig = ''
              add_header Cache-Control "no-store";
              try_files $uri =404;
            '';
          };

          "/" = {
            tryFiles = "$uri $uri/ /index.html";
            extraConfig = ''
              add_header Cache-Control "no-store";
            '';
          };
        }
        // lib.optionalAttrs cfg.roomServer.enable {
          "/socket.io/" = {
            proxyPass = "http://${cfg.roomServer.listenAddress}:${toString cfg.roomServer.port}";
            proxyWebsockets = true;
          };
        }
        // lib.optionalAttrs cfg.managementServer.enable {
          "/mgmt/" = {
            proxyPass = "http://${cfg.managementServer.listenAddress}:${toString cfg.managementServer.port}/";
            proxyWebsockets = true;
          };
          "= /mgmt".return = "301 /mgmt/";
          "/auth/" = {
            proxyPass = "http://${cfg.managementServer.listenAddress}:${toString cfg.managementServer.port}";
          };
        };
      };
    };
  };

  meta.teams = with lib.teams; [ ngi ];
}
