{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    literalExpression
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    types
    ;

  cfg = config.services.policyserv;
in
{
  options.services.policyserv = {
    enable = mkEnableOption "an MSC4294 Policy Server";

    package = mkPackageOption pkgs "policyserv" { };

    settings = mkOption {
      type = types.submodule {
        freeformType = with types; attrsOf str;
        options = {
          PS_DATABASE = mkOption {
            type = types.str;
            default = "postgresql://policyserv@/policyserv?host=/var/run/postgresql";
            description = ''
              URI for the PostgreSQL database.
            '';
          };

          PS_DATABASE_MIGRATIONS_DIR = mkOption {
            type = types.path;
            default = "${cfg.package}/share/policyserv/migrations";
            defaultText = literalExpression "\${config.services.policyserv.package}/share/policyserv/migrations";
            description = ''
              Path to the database migration files.
            '';
          };

          PS_HOMESERVER_NAME = mkOption {
            type = types.str;
            example = "policyserv.example.org";
            description = ''
              Hostname of the policy server.
            '';
          };

          PS_HTTP_BIND = mkOption {
            type = types.str;
            default = "localhost:8080";
            description = ''
              Host and port to bind the HTTP service to.
            '';
          };

          PS_HOMESERVER_SIGNING_KEY_PATH = mkOption {
            type = types.str;
            default = "/var/lib/policyserv/homeserver.key";
            description = ''
              Path to the homeserver signing key.

              Will be generated, if the path does not exist.
            '';
          };

          PS_HOMESERVER_EVENT_SIGNING_KEY_PATH = mkOption {
            type = types.str;
            default = "/var/lib/policyserv/event.key";
            description = ''
              Path to the signing key to sign events.

              Will be generated, if the path does not exist.
            '';
          };
        };
      };
      description = ''
        Environment variables that configure policyserv.

        Check the [documentation](https://github.com/matrix-org/policyserv/blob/main/README.md#deploying)
        for all possible variables.

        Use the {option}`environmentFiles` option to pass secrets.
      '';
    };

    environmentFiles = mkOption {
      type =
        with types;
        listOf (pathWith {
          inStore = false;
        });
      default = [ ];
      example = [ "/run/keys/policyserv.env" ];
      description = ''
        Environment files that can be used to pass secrets.
      '';
    };

    postgres.createLocally = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Whether to enable and set up PostgreSQL locally.

        This will automatically created a `policyserv` database and a local
        user, that can authenticate over UNIX domain sockets with `SO_PEERCRED`.
      '';
    };
  };

  config = mkIf cfg.enable {
    services.postgresql = mkIf cfg.postgres.createLocally {
      enable = true;
      ensureDatabases = [ "policyserv" ];
      ensureUsers = [
        {
          name = "policyserv";
          ensureDBOwnership = true;
        }
      ];
    };

    systemd.services.policyserv = {
      wantedBy = [ "multi-user.target" ];
      wants = [
        "postgresql.service"
        "postgresql-setup.service"
      ];
      after = [
        "postgresql.service"
        "postgresql-setup.service"
      ];
      environment = cfg.settings;
      serviceConfig = {
        DynamicUser = true;
        ExecStartPre = lib.getExe' cfg.package "gen_signing_keys";
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = cfg.environmentFiles;
        Restart = "on-failure";
        StateDirectory = "policyserv";
        WorkingDirectory = "%S/policyserv";
        UMask = "0077";

        CapabilityBoundingSet = [ "" ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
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
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
      };
    };

    services.nginx = {
      upstreams.policyserv.servers.${cfg.settings.PS_HTTP_BIND} = { };
      virtualHosts.${cfg.settings.PS_HOMESERVER_NAME} = {
        forceSSL = true;
        locations."/".proxyPass = "http://policyserv";
      };
    };
  };
}
