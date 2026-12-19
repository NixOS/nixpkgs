{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.opentodo;

  environment =
    lib.mapAttrs (_: v: if lib.isBool v then lib.boolToString v else toString v) cfg.settings
    // {
      OPENTODO_DATA_DIR = "/var/lib/opentodo";
    };

  # The admin subcommands read the data directory and base URL from the
  # environment, so they run with exactly the service's.
  manage = pkgs.writeShellApplication {
    name = "opentodo-manage";
    text = ''
      exec ${lib.getExe' config.systemd.package "systemd-run"} \
        --uid=opentodo \
        --gid=opentodo \
        ${lib.escapeShellArgs (lib.mapAttrsToList (k: v: "--setenv=${k}=${v}") environment)} \
        ${
          lib.optionalString (
            cfg.environmentFile != null
          ) "--property=EnvironmentFile=${lib.escapeShellArg cfg.environmentFile}"
        } \
        --pty \
        --pipe \
        --wait \
        --collect \
        --service-type=exec \
        --quiet \
        -- \
        ${lib.getExe cfg.package} "$@"
    '';
  };
in
{
  options.services.opentodo = {
    enable = lib.mkEnableOption "OpenTodo, a self-hosted task manager";

    package = lib.mkPackageOption pkgs "opentodo" { };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType =
          with lib.types;
          attrsOf (oneOf [
            bool
            int
            str
          ]);

        options.OPENTODO_ADDR = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1:8080";
          description = "Address the server listens on.";
        };
      };
      default = { };
      example = {
        OPENTODO_BASE_URL = "https://todo.example.com";
        OPENTODO_CALDAV = true;
      };
      description = ''
        `OPENTODO_*` environment variables of the server, listed in the
        [configuration reference](https://github.com/OpenTodoApp/OpenTodo/blob/main/docs/self-hosting/configuration.md).
        `OPENTODO_DATA_DIR` is fixed to {file}`/var/lib/opentodo`.

        Values end up in the Nix store; pass secrets through
        [](#opt-services.opentodo.environmentFile).
      '';
    };

    environmentFile = lib.mkOption {
      type = with lib.types; nullOr path;
      default = null;
      example = "/run/secrets/opentodo.env";
      description = ''
        File with further `OPENTODO_*` variables, in the format of systemd's
        `EnvironmentFile=`, for secrets such as `OPENTODO_SETUP_TOKEN` or
        `OPENTODO_OIDC_CLIENT_SECRET`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.opentodo = {
      isSystemUser = true;
      group = "opentodo";
    };
    users.groups.opentodo = { };

    environment.systemPackages = [ manage ];

    systemd.services.opentodo = {
      description = "OpenTodo";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      inherit environment;
      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = lib.optional (cfg.environmentFile != null) cfg.environmentFile;
        User = "opentodo";
        Group = "opentodo";
        StateDirectory = "opentodo";
        StateDirectoryMode = "0700";
        # A restore that cannot restart the server in place exits and is
        # applied on the next start.
        Restart = "on-failure";

        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        PrivateUsers = true;
        RemoveIPC = true;
        NoNewPrivileges = true;
        CapabilityBoundingSet = "";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProcSubset = "pid";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
    };
  };

  meta = {
    doc = ./opentodo.md;
    maintainers = with lib.maintainers; [ shrub24 ];
  };
}
