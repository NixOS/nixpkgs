{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.lk-jwt-service;

  credentialsLoad = lib.filterAttrs (_: lib.hasPrefix "/") cfg.credentials;
  credentialsImport = lib.filterAttrs (_: v: !(lib.hasPrefix "/" v)) cfg.credentials;

  LoadCredential = lib.mapAttrsToList (name: value: "${name}:${value}") credentialsLoad;
  ImportCredential = lib.attrValues credentialsImport;
  credentialsEnvLoad = lib.mapAttrs (name: _value: "%d/${name}") credentialsLoad;
  credentialsEnvImport = lib.mapAttrs (_name: value: "%d/${value}") credentialsImport;
in
{
  meta.maintainers = with lib.maintainers; [ rntpts ];

  # TODO: drop for 27.11
  imports = [
    (lib.mkChangedOptionModule
      [ "services" "lk-jwt-service" "port" ]
      [ "services" "lk-jwt-service" "environment" "LIVEKIT_JWT_BIND" ]
      (config: ":${toString config.services.lk-jwt-service.port}")
    )
    (lib.mkChangedOptionModule
      [ "services" "lk-jwt-service" "keyFile" ]
      [ "services" "lk-jwt-service" "credentials" "LIVEKIT_KEY_FILE" ]
      (config: toString config.services.lk-jwt-service.keyFile)
    )
    (lib.mkRenamedOptionModule
      [ "services" "lk-jwt-service" "livekitUrl" ]
      [ "services" "lk-jwt-service" "environment" "LIVEKIT_URL" ]
    )
  ];

  options.services.lk-jwt-service = {
    enable = lib.mkEnableOption "lk-jwt-service";

    package = lib.mkPackageOption pkgs "lk-jwt-service" { };

    environment = lib.mkOption {
      type = lib.types.submodule { freeformType = lib.types.attrsOf lib.types.str; };
      default = { };
      description = ''
        Environment variables for configuring lk-jwt-service.
        The values in this option will end up in the world-readable nix store. For secret values use the `_FILE` alternatives and specify them using `credentials` or use `environmentFile`.
        Variables in `credentials` take precedence over ones here.

        See <https://github.com/element-hq/lk-jwt-service/blob/main/docs/configuration.md> for available variables.
      '';
    };

    credentials = lib.mkOption {
      type = lib.types.submodule { freeformType = lib.types.attrsOf lib.types.str; };
      default = { };
      example = {
        LIVEKIT_KEY_FILE = "lk-jwt-service.livekit-key";
        LIVEKIT_AS_REGISTRATION_FILE = "/run/secrets/lk-jwt-service_as_registration";
      };
      description = ''
        Environment variables for configuring lk-jwt-service.
        The values here will be interpreted as systemd credentials and passed through LoadCredential if they start with a '/' or ImportCredential otherwise, allowing for encrypted credentials.
        Variables specified here take precedence over ones in `environment`.

        See <https://github.com/element-hq/lk-jwt-service/blob/main/docs/configuration.md> for available variables.
      '';
    };

    environmentFiles = lib.mkOption {
      type = lib.types.listOf (lib.types.pathWith { inStore = false; });
      default = [ ];
      example = "/run/secrets/lk-jwt-service.env";
      description = ''
        Paths to files containing environment variables for lk-jwt-service. These files do not need to be accessible to the service user.
        This can be used as an alternative to `credentials` to specify secret values or the load the entire configuration impurely.

        See <https://github.com/element-hq/lk-jwt-service/blob/main/docs/configuration.md> for available variables.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.lk-jwt-service = {
      description = "Minimal service to issue LiveKit JWTs for MatrixRTC";
      documentation = [ "https://github.com/element-hq/lk-jwt-service" ];
      wantedBy = [ "multi-user.target" ];

      environment = cfg.environment // credentialsEnvLoad // credentialsEnvImport;

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;

        inherit LoadCredential ImportCredential;
        EnvironmentFile = cfg.environmentFiles;

        Restart = "on-failure";
        RestartSec = 5;
        DynamicUser = true;

        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        PrivateDevices = true;
        PrivateMounts = true;
        PrivateUsers = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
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
          "~@privileged"
          "~@resources"
        ];
        UMask = "0077";
      };
    };
  };
}
