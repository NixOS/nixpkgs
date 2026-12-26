{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.wealthfolio;
in
{
  options.services.wealthfolio = {
    enable = lib.mkEnableOption "Wealthfolio personal investment tracker";
    package = lib.mkPackageOption pkgs "wealthfolio-server" { };

    address = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "The IP address the Wealthfolio server binds to.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8088;
      description = "The port the Wealthfolio server listens on.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to automatically open the specified port in the system firewall.";
    };

    secretKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = lib.literalExpression "config.age.secrets.wealthfolio-key.path";
      description = ''
        Path to a file containing the 32-byte secret key used for encrypting sensitive data
        at rest (broker credentials, API keys) and signing JWT tokens.

        Generate with: `openssl rand -base64 32`.

        Note: Losing this key means losing access to all stored encrypted secrets.
        There is no recovery.
      '';
    };

    authPasswordHashFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = lib.literalExpression "config.age.secrets.wealthfolio-hash.path";
      description = ''
        Path to a file containing the Argon2id PHC string defining the login password.
        Required for web access unless `authRequired` is false or `oidc.enable` is true.

        Generate with: `printf 'your-password' | argon2 yoursalt16chars! -id -e`
      '';
    };

    authRequired = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to require internal authentication.

        Security Note: The server panics at startup if the listener is bound to a
        non-loopback address and authentication is disabled. Set this to `false`
        only if a reverse proxy handles authentication for you.
      '';
    };

    corsAllowOrigins = lib.mkOption {
      type = lib.types.str;
      default = "*";
      example = "https://wealthfolio.example.com";
      description = ''
        Comma-separated list of allowed CORS origins.

        Security Note: The server panics at startup if `*` is used while authentication
        is enabled, as this is a CSRF vector. Set explicit origins matching your
        deployment URL (scheme + host + port).
      '';
    };

    authTokenTtlMinutes = lib.mkOption {
      type = lib.types.ints.positive;
      default = 60;
      description = "JWT access token lifetime in minutes. (e.g., 1440 for 24h, 10080 for 7d).";
    };

    cookieSecure = lib.mkOption {
      type = lib.types.enum [
        "auto"
        "true"
        "false"
      ];
      default = "auto";
      description = ''
        Controls the Secure attribute on the authentication session cookie.
        - auto: Sets Secure based on HTTPS protocol.
        - true: Always sets Secure (Use behind a reverse proxy that terminates HTTPS).
        - false: Never sets Secure (Not recommended).
      '';
    };

    requestTimeoutMs = lib.mkOption {
      type = lib.types.ints.positive;
      default = 300000;
      description = "HTTP request timeout in milliseconds. Default (5m) accommodates large broker syncs.";
    };

    logFormat = lib.mkOption {
      type = lib.types.enum [
        "text"
        "json"
      ];
      default = "text";
      description = "Log output format. `json` is recommended if shipping to log aggregators.";
    };

    requireDatabaseEncryption = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Enforces database encryption.

        WARNING: This does not encrypt an existing database. If you have an existing
        plaintext database, you must keep this `false`, stop the service, and manually
        run `wealthfolio-server db encrypt` against your data directory before enabling.
      '';
    };

    oidc = {
      enable = lib.mkEnableOption "OIDC authentication for Wealthfolio";

      issuerUrl = lib.mkOption {
        type = lib.types.nullOr lib.types.nonEmptyStr;
        default = null;
        example = "https://auth.example.com/application/o/wealthfolio/";
        description = ''
          OIDC issuer URL. Discovery queries `<issuerUrl>/.well-known/openid-configuration`.
          Required when `oidc.enable` is true.
        '';
      };

      clientId = lib.mkOption {
        type = lib.types.nullOr lib.types.nonEmptyStr;
        default = null;
        example = "wealthfolio";
        description = ''
          OIDC client ID registered with the identity provider.
          Required when `oidc.enable` is true.
        '';
      };

      clientSecretFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = lib.literalExpression "config.age.secrets.wealthfolio-oidc-secret.path";
        description = ''
          Path to a file containing the OIDC client secret for confidential clients.
          Optional because PKCE is always used; omit for public clients.
        '';
      };

      redirectUrl = lib.mkOption {
        type = lib.types.nullOr lib.types.nonEmptyStr;
        default = null;
        example = "https://wealthfolio.example.com/api/v1/auth/oidc/callback";
        description = ''
          OIDC redirect callback URL registered with the identity provider and reachable by browsers.
          Required when `oidc.enable` is true.
        '';
      };

      scopes = lib.mkOption {
        type = lib.types.listOf lib.types.nonEmptyStr;
        default = [
          "openid"
          "email"
          "profile"
        ];
        description = "OIDC scopes to request from the identity provider.";
      };

      allowedEmails = lib.mkOption {
        type = lib.types.listOf lib.types.nonEmptyStr;
        default = [ ];
        example = [ "you@example.com" ];
        description = ''
          Email addresses allowed to sign in via OIDC (matched against the ID token's
          `email` claim when `email_verified` is `true`).

          When `oidc.enable` is true, at least one of `allowedEmails`, `allowedSubs`, or
          `allowAny` must be configured.
        '';
      };

      allowedSubs = lib.mkOption {
        type = lib.types.listOf lib.types.nonEmptyStr;
        default = [ ];
        example = [ "00000000-0000-0000-0000-000000000000" ];
        description = ''
          OIDC subject (`sub`) claims allowed to sign in. Recommended over `allowedEmails`
          on shared or multi-tenant identity providers.

          When `oidc.enable` is true, at least one of `allowedEmails`, `allowedSubs`, or
          `allowAny` must be configured.
        '';
      };

      allowAny = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to allow any user authenticated by the identity provider when neither
          `allowedEmails` nor `allowedSubs` is set.

          Security Note: Only safe on a dedicated single-user identity provider; on a
          shared or multi-tenant provider this grants every authenticated user full access.
        '';
      };

      postLogoutRedirectUrl = lib.mkOption {
        type = lib.types.nullOr lib.types.nonEmptyStr;
        default = null;
        example = "https://wealthfolio.example.com/";
        description = ''
          URL the identity provider redirects to after RP-Initiated Logout. Must be
          registered with the identity provider. When `null`, the parameter is omitted.
        '';
      };

      rpLogout = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to perform RP-Initiated Logout when the identity provider advertises
          an `end_session_endpoint`. Set to `false` to force local-only logout.
        '';
      };

      caFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = "/etc/ssl/certs/internal-ca.pem";
        description = ''
          Path to a PEM bundle of extra root certificates trusted for OIDC HTTP traffic
          only (e.g., an identity provider behind a private CA).
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    networking.firewall.allowedTCPPorts = lib.optional cfg.openFirewall cfg.port;

    assertions = [
      {
        assertion = cfg.secretKeyFile != null;
        message = "services.wealthfolio: secretKeyFile must be provided.";
      }
      {
        assertion = cfg.authRequired -> (cfg.authPasswordHashFile != null || cfg.oidc.enable);
        message = "services.wealthfolio: authPasswordHashFile must be provided or oidc.enable must be true when authRequired is true.";
      }
      {
        assertion = (cfg.authRequired || cfg.oidc.enable) -> cfg.corsAllowOrigins != "*";
        message = "services.wealthfolio: corsAllowOrigins cannot be '*' when authentication is enabled. Provide an explicit domain.";
      }
      {
        assertion = cfg.oidc.enable -> cfg.oidc.issuerUrl != null;
        message = "services.wealthfolio: oidc.issuerUrl must be provided when oidc.enable is true.";
      }
      {
        assertion = cfg.oidc.enable -> cfg.oidc.clientId != null;
        message = "services.wealthfolio: oidc.clientId must be provided when oidc.enable is true.";
      }
      {
        assertion = cfg.oidc.enable -> cfg.oidc.redirectUrl != null;
        message = "services.wealthfolio: oidc.redirectUrl must be provided when oidc.enable is true.";
      }
      {
        assertion =
          cfg.oidc.enable
          -> (cfg.oidc.allowedEmails != [ ] || cfg.oidc.allowedSubs != [ ] || cfg.oidc.allowAny);
        message = "services.wealthfolio: at least one of oidc.allowedEmails, oidc.allowedSubs, or oidc.allowAny must be set when oidc.enable is true.";
      }
    ];

    systemd.services.wealthfolio = {
      description = "Wealthfolio server service daemon.";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      environment = {
        WF_LISTEN_ADDR = "${cfg.address}:${toString cfg.port}";
        WF_DATA_DIR = "/var/lib/wealthfolio";
        WF_DB_PATH = "/var/lib/wealthfolio/wealthfolio.db";
        WF_AUTH_REQUIRED = lib.boolToString cfg.authRequired;
        WF_CORS_ALLOW_ORIGINS = cfg.corsAllowOrigins;
        WF_AUTH_TOKEN_TTL_MINUTES = toString cfg.authTokenTtlMinutes;
        WF_COOKIE_SECURE = cfg.cookieSecure;
        WF_REQUEST_TIMEOUT_MS = toString cfg.requestTimeoutMs;
        WF_LOG_FORMAT = cfg.logFormat;
        WF_DB_REQUIRE_ENCRYPTION = lib.boolToString cfg.requireDatabaseEncryption;
      }
      // lib.optionalAttrs cfg.oidc.enable (
        {
          WF_OIDC_ISSUER_URL = cfg.oidc.issuerUrl;
          WF_OIDC_CLIENT_ID = cfg.oidc.clientId;
          WF_OIDC_REDIRECT_URL = cfg.oidc.redirectUrl;
          WF_OIDC_ALLOW_ANY = lib.boolToString cfg.oidc.allowAny;
          WF_OIDC_RP_LOGOUT = lib.boolToString cfg.oidc.rpLogout;
        }
        // lib.optionalAttrs (cfg.oidc.scopes != [ ]) {
          WF_OIDC_SCOPES = lib.concatStringsSep " " cfg.oidc.scopes;
        }
        // lib.optionalAttrs (cfg.oidc.allowedEmails != [ ]) {
          WF_OIDC_ALLOWED_EMAILS = lib.concatStringsSep "," cfg.oidc.allowedEmails;
        }
        // lib.optionalAttrs (cfg.oidc.allowedSubs != [ ]) {
          WF_OIDC_ALLOWED_SUBS = lib.concatStringsSep "," cfg.oidc.allowedSubs;
        }
        // lib.optionalAttrs (cfg.oidc.postLogoutRedirectUrl != null) {
          WF_OIDC_POST_LOGOUT_REDIRECT_URL = cfg.oidc.postLogoutRedirectUrl;
        }
        // lib.optionalAttrs (cfg.oidc.caFile != null) {
          WF_OIDC_CA_FILE = cfg.oidc.caFile;
        }
      );

      script = ''
        ${lib.optionalString (
          cfg.secretKeyFile != null
        ) "export WF_SECRET_KEY=$(<\"$CREDENTIALS_DIRECTORY/secret_key\")"}
        ${lib.optionalString (
          cfg.authPasswordHashFile != null
        ) "export WF_AUTH_PASSWORD_HASH=$(<\"$CREDENTIALS_DIRECTORY/auth_hash\")"}
        ${lib.optionalString (
          cfg.oidc.enable && cfg.oidc.clientSecretFile != null
        ) "export WF_OIDC_CLIENT_SECRET=\"$(<\"$CREDENTIALS_DIRECTORY/oidc_client_secret\")\""}

        exec ${lib.getExe cfg.package}
      '';

      serviceConfig = {
        LoadCredential =
          lib.optional (cfg.secretKeyFile != null) "secret_key:${cfg.secretKeyFile}"
          ++ lib.optional (cfg.authPasswordHashFile != null) "auth_hash:${cfg.authPasswordHashFile}"
          ++ lib.optional (
            cfg.oidc.enable && cfg.oidc.clientSecretFile != null
          ) "oidc_client_secret:${cfg.oidc.clientSecretFile}";

        DynamicUser = true;
        StateDirectory = "wealthfolio";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
      };
    };
  };

  meta = {
    maintainers = with lib.maintainers; [ luuumine ];
  };
}
