{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.antigravity-hub;
  defaultUser = "antigravity-hub";
  defaultGroup = defaultUser;
  defaultStateDir = "/var/lib/antigravity-hub";
  jsonFormat = pkgs.formats.json { };
  settingsFile = jsonFormat.generate "antigravity-hub-settings.json" cfg.settings;
in
{
  options.services.antigravity-hub = {
    enable = lib.mkEnableOption "Antigravity Hub";

    package = lib.mkPackageOption pkgs "antigravity-cli" {
      extraDescription = ''
        Note that this defaults to `pkgs.antigravity-cli` (which provides the
        headless `--hub` mode), not the `pkgs.antigravity-hub` desktop
        application.
      '';
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 5387;
      description = ''
        TCP port on which the Antigravity Hub listens on `127.0.0.1`.
      '';
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = defaultUser;
      example = "alice";
      description = ''
        User account under which Antigravity Hub runs.
        By default, a system user named `${defaultUser}` is created.
      '';
    };

    group = lib.mkOption {
      type = lib.types.str;
      default =
        if cfg.user == defaultUser then
          defaultGroup
        else
          config.users.users.${cfg.user}.group or defaultGroup;
      defaultText = lib.literalMD ''
        `${defaultGroup}` when using the default user, otherwise the primary
        group of {option}`services.antigravity-hub.user`.
      '';
      example = "users";
      description = ''
        Group under which Antigravity Hub runs.
        By default, a system group named `${defaultGroup}` is created when
        using the default user.
      '';
    };

    workingDirectory = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/home/alice/projects";
      description = ''
        Working directory for the Antigravity Hub process.
        Defaults to `${defaultStateDir}` when using the default user.
      '';
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.git pkgs.nodejs pkgs.ripgrep ]";
      description = ''
        Additional packages to add to the Antigravity Hub service {env}`PATH`.
      '';
    };

    settings = lib.mkOption {
      type = jsonFormat.type;
      default = { };
      example = {
        modelProvider = "gemini";
      };
      description = ''
        Session settings passed to `agy` via `--settings` (never saved back to
        disk).
      '';
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        GOOGLE_GEMINI_BASE_URL = "https://proxy.example.com";
      };
      description = ''
        Additional environment variables to pass to the Antigravity Hub
        process. Do not put secrets here; use
        {option}`services.antigravity-hub.environmentFile` instead.
      '';
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/run/secrets/antigravity-hub.env";
      description = ''
        Environment file as defined in {manpage}`systemd.exec(5)` for secrets
        such as {env}`GEMINI_API_KEY` or gateway credentials.
      '';
    };

    extraFlags = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "--sandbox" ];
      description = "Extra command-line flags passed to `agy`.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.${defaultUser} = lib.mkIf (cfg.user == defaultUser) {
      isSystemUser = true;
      group = cfg.group;
      home = defaultStateDir;
      description = "Antigravity Hub service user";
    };

    users.groups.${defaultGroup} = lib.mkIf (cfg.group == defaultGroup) { };

    systemd.services.antigravity-hub = {
      description = "Antigravity Hub";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];

      path =
        [ pkgs.bash ]
        ++ cfg.extraPackages
        ++ [
          "/run/wrappers"
          "/run/current-system/sw"
        ]
        ++ lib.optional (cfg.user != defaultUser) "/etc/profiles/per-user/${cfg.user}";

      environment = {
        AGY_ENABLE_HUB = "1";
        AGY_CLI_DISABLE_AUTO_UPDATE = "1";
      }
      // cfg.environment;

      script = ''
        if [ -z "''${ANTIGRAVITY_SERVER_CSRF_TOKEN:-}" ]; then
          export ANTIGRAVITY_SERVER_CSRF_TOKEN="$(cat /proc/sys/kernel/random/uuid)"
        fi
        exec ${
          lib.escapeShellArgs (
            [
              (lib.getExe cfg.package)
              "--hub"
              "--hub-port"
              (toString cfg.port)
            ]
            ++ lib.optionals (cfg.settings != { }) [
              "--settings"
              "${settingsFile}"
            ]
            ++ cfg.extraFlags
          )
        }
      '';

      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;
        StateDirectory = lib.mkIf (cfg.user == defaultUser) "antigravity-hub";
        StateDirectoryMode = lib.mkIf (cfg.user == defaultUser) "0700";
        WorkingDirectory = lib.mkIf (cfg.workingDirectory != null || cfg.user == defaultUser) (
          if cfg.workingDirectory != null then cfg.workingDirectory else defaultStateDir
        );
        EnvironmentFile = lib.mkIf (cfg.environmentFile != null) [ cfg.environmentFile ];
        Restart = "on-failure";
        RestartSec = 5;

        # Hardening (conservative so coding agent toolchains and sandboxes still work)
        AmbientCapabilities = "";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        RestrictRealtime = true;
      };
    };
  };

  meta = {
    doc = ./antigravity-hub.md;
    maintainers = with lib.maintainers; [ seirl ];
  };
}
