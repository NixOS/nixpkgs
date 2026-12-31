{
  config,
  options,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.services.zitadel;

  settingsFormat = pkgs.formats.yaml { };
in
{
  options.services.zitadel =
    let
      inherit (lib)
        mkEnableOption
        mkOption
        mkPackageOption
        types
        ;
    in
    {
      enable = mkEnableOption "ZITADEL, a user and identity access management platform";

      package = mkPackageOption pkgs "ZITADEL" { default = [ "zitadel" ]; };

      user = mkOption {
        type = types.str;
        default = "zitadel";
        description = "The user to run ZITADEL under.";
      };

      group = mkOption {
        type = types.str;
        default = "zitadel";
        description = "The group to run ZITADEL under.";
      };

      openFirewall = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether to open the port specified in `listenPort` in the firewall.
        '';
      };

      masterKeyFile = mkOption {
        type = types.path;
        description = ''
          Path to a file containing a master encryption key for ZITADEL. The
          key must be 32 bytes.
        '';
      };

      tlsMode = mkOption {
        type = types.enum [
          "external"
          "enabled"
          "disabled"
        ];
        default = "external";
        example = "enabled";
        description = ''
          The TLS mode to use. Options are:

          - enabled: ZITADEL accepts HTTPS connections directly. You must
            configure TLS if this option is selected.
          - external: ZITADEL forces HTTPS connections, with TLS terminated at a
            reverse proxy.
          - disabled: ZITADEL accepts HTTP connections only. Should only be used
            for testing.
        '';
      };

      settings = mkOption {
        type = lib.types.submodule {
          freeformType = settingsFormat.type;

          options = {
            Port = mkOption {
              type = types.port;
              default = 8080;
              description = "The port that ZITADEL listens on.";
            };

            TLS = {
              KeyPath = mkOption {
                type = types.nullOr types.path;
                default = null;
                description = "Path to the TLS certificate private key.";
              };
              Key = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = ''
                  The TLS certificate private key, as a base64-encoded string.

                  Note that the contents of this option will be added to the Nix
                  store as world-readable plain text. Set
                  [KeyPath](#opt-services.zitadel.settings.TLS.KeyPath) instead
                  if this is undesired.
                '';
              };
              CertPath = mkOption {
                type = types.nullOr types.path;
                default = null;
                description = "Path to the TLS certificate.";
              };
              Cert = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = ''
                  The TLS certificate, as a base64-encoded string.

                  Note that the contents of this option will be added to the Nix
                  store as world-readable plain text. Set
                  [CertPath](#opt-services.zitadel.settings.TLS.CertPath) instead
                  if this is undesired.
                '';
              };
            };
          };
        };
        default = { };
        example = lib.literalExpression ''
          {
            Port = 8123;
            ExternalDomain = "example.com";
            TLS = {
              CertPath = "/path/to/cert.pem";
              KeyPath = "/path/to/cert.key";
            };
            Database.postgres.Host = "db.example.com";
          };
        '';
        description = ''
          Contents of the runtime configuration file. See
          <https://zitadel.com/docs/self-hosting/manage/configure> for more
          details.
        '';
      };

      extraSettingsPaths = mkOption {
        type = types.listOf types.path;
        default = [ ];
        description = ''
          A list of paths to extra settings files. These will override the
          values set in [settings](#opt-services.zitadel.settings). Useful if
          you want to keep sensitive secrets out of the Nix store.
        '';
      };

      steps = mkOption {
        type = settingsFormat.type;
        default = { };
        example = lib.literalExpression ''
          {
            FirstInstance = {
              InstanceName = "Example";
              Org.Human = {
                UserName = "foobar";
                FirstName = "Foo";
                LastName = "Bar";
              };
            };
          }
        '';
        description = ''
          Contents of the database initialization config file. See
          <https://zitadel.com/docs/self-hosting/manage/configure> for more
          details.
        '';
      };

      extraStepsPaths = mkOption {
        type = types.listOf types.path;
        default = [ ];
        description = ''
          A list of paths to extra steps files. These will override the values
          set in [steps](#opt-services.zitadel.steps). Useful if you want to
          keep sensitive secrets out of the Nix store.
        '';
      };

      login = {
        enable = mkEnableOption ''
          the ZITADEL login application (Login V2).

          It serves the login pages under `/ui/v2/login` and has to be
          reachable there on the same host name as ZITADEL itself, so the
          reverse proxy in front of ZITADEL must send that path to
          [](#opt-services.zitadel.login.port).

          On a new instance the module creates the service user that the
          login application needs and enables Login V2. An existing instance
          keeps its login: create a service user with the role
          `IAM_LOGIN_CLIENT` and a personal access token for it, put the token
          into [](#opt-services.zitadel.login.tokenFile), and switch the
          instance to Login V2 in its feature settings
        '';

        package = mkPackageOption pkgs "zitadel-login" { };

        listenAddress = mkOption {
          type = types.str;
          default = "127.0.0.1";
          example = "0.0.0.0";
          description = "The address the login application listens on.";
        };

        port = mkOption {
          type = types.port;
          default = 3000;
          example = 3001;
          description = "The port the login application listens on.";
        };

        apiUrl = mkOption {
          type = types.str;
          default = "${
            if cfg.tlsMode == "enabled" then "https" else "http"
          }://localhost:${toString cfg.settings.Port}";
          defaultText = lib.literalExpression ''
            "http://localhost:''${toString config.services.zitadel.settings.Port}"
          '';
          example = "http://127.0.0.1:8080";
          description = ''
            The URL under which the login application reaches the ZITADEL API.
            The default is `https` if
            [](#opt-services.zitadel.tlsMode) is `enabled`.
          '';
        };

        tokenFile = mkOption {
          type = types.path;
          default = "/var/lib/zitadel/login-client.pat";
          example = "/run/secrets/zitadel-login-client.pat";
          description = ''
            Path to a file with the personal access token of the service user
            that the login application uses. The file must be readable by
            [](#opt-services.zitadel.user).

            A new instance writes this token to the default path during its
            first start.
          '';
        };

        environment = mkOption {
          type = types.attrsOf types.str;
          default = { };
          example = {
            EMAIL_VERIFICATION = "true";
          };
          description = ''
            Additional environment variables for the login application. See
            <https://github.com/zitadel/zitadel/tree/main/apps/login> for
            what it reads.
          '';
        };
      };
    };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          cfg.tlsMode == "enabled"
          -> (
            (cfg.settings.TLS.Key != null || cfg.settings.TLS.KeyPath != null)
            && (cfg.settings.TLS.Cert != null || cfg.settings.TLS.CertPath != null)
          );
        message = ''
          A TLS certificate and key must be configured in
          services.zitadel.settings.TLS if services.zitadel.tlsMode is enabled.
        '';
      }
    ];

    # NixOS releases before 27.05 shipped ZITADEL 2.71, so an installation
    # from then may still have a database of that version.
    warnings =
      lib.optional
        (
          lib.versionOlder config.system.stateVersion "27.05"
          && options.services.zitadel.package.highestPrio >= (lib.mkOptionDefault { }).priority
        )
        ''
          ZITADEL was updated from 2.71 to 4.x. A database created by 2.71 is
          migrated when the service starts, and the migration cannot be
          undone. Upstream supports this upgrade only by way of 3.4.x, which
          is not packaged; the package carries a patch for the direct
          upgrade. Back up the database before starting the new version.
          Set services.zitadel.package to suppress this warning.
        '';

    # Since 4.0.0, new instances use Login V2 by default, which is a separate
    # application. Keep them on the Login V1 that is built into the zitadel
    # binary unless that application is enabled here. This only affects
    # instances created after it is set.
    services.zitadel.settings.DefaultInstance.Features.LoginV2.Required =
      lib.mkDefault cfg.login.enable;

    # The service user of the login application and its token, which a new
    # instance creates during its first start.
    services.zitadel.steps.FirstInstance = lib.mkIf cfg.login.enable {
      LoginClientPatPath = lib.mkDefault cfg.login.tokenFile;
      Org.LoginClient = {
        Machine = {
          Username = lib.mkDefault "login-client";
          Name = lib.mkDefault "Login Client";
        };
        Pat.ExpirationDate = lib.mkDefault "2099-01-01T00:00:00Z";
      };
    };

    # Since 4.0.0, ZITADEL sends anonymized usage data to zitadel.com by
    # default.
    services.zitadel.settings.ServicePing.Enabled = lib.mkDefault false;

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.settings.Port ];

    systemd.services.zitadel = {
      description = "ZITADEL identity access management";
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "simple";
        ExecStart =
          let
            configFile = settingsFormat.generate "config.yaml" cfg.settings;
            stepsFile = settingsFormat.generate "steps.yaml" cfg.steps;

            args = lib.cli.toCommandLineShellGNU { } {
              config = cfg.extraSettingsPaths ++ [ configFile ];
              steps = cfg.extraStepsPaths ++ [ stepsFile ];
              masterkeyFile = cfg.masterKeyFile;
              inherit (cfg) tlsMode;
            };
          in
          "${lib.getExe cfg.package} start-from-init ${args}";
        User = cfg.user;
        Group = cfg.group;
        Restart = "on-failure";
        # ZITADEL writes the token of the login application here.
        StateDirectory = lib.mkIf cfg.login.enable "zitadel";
        StateDirectoryMode = lib.mkIf cfg.login.enable "0750";
      };
    };

    systemd.services.zitadel-login = lib.mkIf cfg.login.enable {
      description = "ZITADEL login application";
      wantedBy = [ "multi-user.target" ];
      after = [ "zitadel.service" ];
      requires = [ "zitadel.service" ];

      environment = {
        HOSTNAME = cfg.login.listenAddress;
        PORT = toString cfg.login.port;
        ZITADEL_API_URL = cfg.login.apiUrl;
      }
      # ZITADEL finds the instance by the host name of the request, and with
      # TLS terminated at a reverse proxy it wants to be told that the request
      # arrived over HTTPS.
      // lib.optionalAttrs (cfg.settings ? ExternalDomain) {
        CUSTOM_REQUEST_HEADERS =
          "Host:${cfg.settings.ExternalDomain}"
          + lib.optionalString (cfg.tlsMode == "external") ",X-Forwarded-Proto:https";
      }
      // cfg.login.environment;

      serviceConfig = {
        Type = "simple";
        # On a new instance ZITADEL writes the token only once its setup has
        # run, which is after its unit counts as started.
        ExecStartPre = pkgs.writeShellScript "zitadel-login-wait-for-token" ''
          for _ in $(seq 180); do
            [ -s ${lib.escapeShellArg cfg.login.tokenFile} ] && exit 0
            sleep 1
          done
          echo "no token in ${cfg.login.tokenFile}" >&2
          exit 1
        '';
        ExecStart = pkgs.writeShellScript "zitadel-login-start" ''
          ZITADEL_SERVICE_USER_TOKEN="$(< ${lib.escapeShellArg cfg.login.tokenFile})"
          export ZITADEL_SERVICE_USER_TOKEN
          exec ${lib.getExe cfg.login.package}
        '';
        TimeoutStartSec = "4min";
        User = cfg.user;
        Group = cfg.group;
        Restart = "on-failure";
        RestartSec = "5s";
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProtectHome = true;
        ProtectSystem = "strict";
      };
    };

    users.users.zitadel = lib.mkIf (cfg.user == "zitadel") {
      isSystemUser = true;
      group = cfg.group;
    };
    users.groups.zitadel = lib.mkIf (cfg.group == "zitadel") { };
  };

  meta.maintainers = with lib.maintainers; [ fraggerfox ];
}
