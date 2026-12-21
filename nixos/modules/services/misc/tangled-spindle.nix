{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.tangled-spindle;

  inherit (lib)
    mkEnableOption
    mkOption
    mkPackageOption
    types
    ;

  settingsType = types.attrsOf (
    types.nullOr (
      types.oneOf [
        types.bool
        types.int
        types.str
        (types.listOf types.str)
      ]
    )
  );

  toEnv =
    value:
    if lib.isBool value then
      lib.boolToString value
    else if lib.isList value then
      lib.concatStringsSep "," value
    else
      toString value;

  environment = lib.mapAttrs (_: toEnv) (lib.filterAttrs (_: value: value != null) cfg.settings);

  listenPort = addr: lib.toInt (lib.last (lib.splitString ":" addr));

  # The CLI subcommands (allowlist, ban, ...) write the service's database,
  # so they need its environment and must not leave files owned by root behind
  wrapper = pkgs.writeShellScriptBin "spindle" ''
    ${lib.concatStrings (
      lib.mapAttrsToList (name: value: "export ${name}=${lib.escapeShellArg value}\n") (
        removeAttrs environment [ "SPINDLE_SERVER_KEY_PATH" ]
      )
    )}
    ${lib.optionalString (cfg.environmentFile != null) ''
      set -a
      source ${lib.escapeShellArg cfg.environmentFile}
      set +a
    ''}
    if [ "$(id -u)" = 0 ]; then
      exec ${lib.getExe' pkgs.util-linux "runuser"} -u ${lib.escapeShellArg cfg.user} -- ${lib.getExe cfg.package} "$@"
    fi
    exec ${lib.getExe cfg.package} "$@"
  '';
in
{
  options.services.tangled-spindle = {
    enable = mkEnableOption "spindle, the Tangled CI runner";

    package = mkPackageOption pkgs "tangled-spindle" { };

    user = mkOption {
      type = types.str;
      default = "spindle";
      description = "User spindle runs as.";
    };

    group = mkOption {
      type = types.str;
      default = "spindle";
      description = "Group spindle runs as.";
    };

    keyFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/spindle-key.pem";
      description = ''
        PEM file with the EC P-256 private key behind the spindle's DID document.
        Generate one with `openssl ecparam -name prime256v1 -genkey -noout -out spindle-key.pem`
        and keep a backup, since other services stop trusting the spindle for some time if it changes.
        It is passed to the service as a systemd credential, so it can be readable by root only.
      '';
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/spindle.env";
      description = ''
        Environment file as defined in {manpage}`systemd.exec(5)`,
        for secrets such as S3 credentials.
        Its variables override the ones set in {option}`services.tangled-spindle.settings`.
      '';
    };

    docker.enable = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Whether to enable Docker and give spindle access to it,
        which the `nixery` engine runs workflow steps in.
        Membership in the `docker` group is equivalent to root access.
      '';
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the port of {option}`services.tangled-spindle.settings.SPINDLE_SERVER_LISTEN_ADDR`.";
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = settingsType;

        options = {
          SPINDLE_SERVER_HOSTNAME = mkOption {
            type = types.str;
            example = "spindle.example.com";
            description = "Public hostname of the spindle, which is also its `did:web` identity.";
          };

          SPINDLE_SERVER_OWNER = mkOption {
            type = types.str;
            example = "did:plc:abcdefghijklmnopqrstuvwx";
            description = "DID of the spindle's owner.";
          };

          SPINDLE_SERVER_ADMINS = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "DIDs that can manage the allow-list, bans, quotas and invite codes, besides the owner.";
          };

          SPINDLE_SERVER_ADMISSION = mkOption {
            type = types.enum [
              "closed"
              "open"
            ];
            default = "closed";
            description = ''
              Who the spindle runs CI for. `closed` serves only the owner, admins and the allow-list,
              `open` serves anyone who isn't banned.
            '';
          };

          SPINDLE_SERVER_LISTEN_ADDR = mkOption {
            type = types.str;
            default = "127.0.0.1:6555";
            description = ''
              Address the spindle listens on.
              The default suits a reverse proxy in front, which must pass websocket upgrades.
            '';
          };

          SPINDLE_SERVER_METRICS_LISTEN_ADDR = mkOption {
            type = types.str;
            default = "127.0.0.1:9091";
            description = "Address the Prometheus metrics server listens on.";
          };

          SPINDLE_SERVER_DB_PATH = mkOption {
            type = types.str;
            default = "/var/lib/spindle/spindle.db";
            description = "Path of the spindle's SQLite database.";
          };

          SPINDLE_SERVER_REPO_DIR = mkOption {
            type = types.str;
            default = "/var/lib/spindle/repos";
            description = "Directory synced git repositories live in.";
          };

          SPINDLE_SERVER_HYDRANT_DIR = mkOption {
            type = types.str;
            default = "/var/lib/spindle/hydrant";
            description = "Directory of the embedded hydrant that backfills repository records.";
          };

          SPINDLE_ARTIFACT_STORES_DISK_DIR = mkOption {
            type = types.nullOr types.str;
            default = "/var/log/spindle";
            description = "Directory workflow logs and artifacts are stored in. Set to `null` to use S3 only.";
          };

          SPINDLE_CONTACT_EMAIL = mkOption {
            type = types.str;
            example = "admin@spindle.example.com";
            description = "Operator contact email.";
          };
        };
      };
      description = ''
        Environment variables spindle is configured with.
        Lists are joined with commas and `null` values are left out.
        See the [spindle configuration reference](https://docs.tangled.org/reference/spindle-config/)
        for all of them.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.tangled-spindle.settings = {
      SPINDLE_SERVER_KEY_PATH = lib.mkIf (cfg.keyFile != null) "%d/spindle-key";
    };

    environment.systemPackages = [ wrapper ];

    virtualisation.docker.enable = lib.mkIf cfg.docker.enable true;

    users.users = lib.mkIf (cfg.user == "spindle") {
      spindle = {
        isSystemUser = true;
        home = "/var/lib/spindle";
        inherit (cfg) group;
        extraGroups = lib.optional cfg.docker.enable "docker";
      };
    };

    users.groups = lib.mkIf (cfg.group == "spindle") { spindle = { }; };

    systemd.services.tangled-spindle = {
      description = "Tangled CI runner";
      after = [ "network-online.target" ] ++ lib.optional cfg.docker.enable "docker.service";
      wants = [ "network-online.target" ];
      requires = lib.optional cfg.docker.enable "docker.service";
      wantedBy = [ "multi-user.target" ];

      path = [ pkgs.gitMinimal ];

      inherit environment;

      serviceConfig = {
        User = cfg.user;
        Group = cfg.group;
        StateDirectory = "spindle";
        StateDirectoryMode = "0750";
        LogsDirectory = "spindle";
        WorkingDirectory = "/var/lib/spindle";
        EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
        LoadCredential = lib.mkIf (cfg.keyFile != null) "spindle-key:${cfg.keyFile}";
        ExecStart = lib.getExe cfg.package;
        # Paths moved out of the state and logs directories
        ReadWritePaths = map (path: "-${path}") (
          lib.unique (
            [
              (dirOf cfg.settings.SPINDLE_SERVER_DB_PATH)
              cfg.settings.SPINDLE_SERVER_REPO_DIR
              cfg.settings.SPINDLE_SERVER_HYDRANT_DIR
            ]
            ++ lib.optional (
              cfg.settings.SPINDLE_ARTIFACT_STORES_DISK_DIR != null
            ) cfg.settings.SPINDLE_ARTIFACT_STORES_DISK_DIR
          )
        );
        Restart = "on-failure";
        RestartSec = 5;
        # Running workflows get time to finish
        TimeoutStopSec = 600;
        CapabilityBoundingSet = [ "" ];
        NoNewPrivileges = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        ProtectHostname = true;
        ProtectClock = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
        SystemCallArchitectures = "native";
        UMask = "0077";
      };
    };

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [
      (listenPort cfg.settings.SPINDLE_SERVER_LISTEN_ADDR)
    ];
  };

  meta.maintainers = with lib.maintainers; [ esteve ];
}
