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
  meta.maintainers = with lib.maintainers; [
    quadradical
    rntpts
  ];

  imports = [
    (lib.mkRenamedOptionModule
      [ "services" "lk-jwt-service" "port" ]
      [ "services" "lk-jwt-service" "environment" "LIVEKIT_JWT_PORT" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "lk-jwt-service" "keyFile" ]
      [ "services" "lk-jwt-service" "credentials" "LIVEKIT_KEY_FILE" ]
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
        The values in this option will end up in the world-readable nix store. For secret values use the `_FILE` alternatives and specify them using `credentials` or `environmentFile`.
        Variables in `credentials` take precedence over ones here.

        See <https://github.com/element-hq/lk-jwt-service/blob/main/docs/configuration.md> for available variables.
      '';
    };

    credentials = lib.mkOption {
      type = lib.types.submodule { freeformType = lib.types.attrsOf lib.types.str; };
      default = { };
      example = {
        LIVEKIT_KEY_FILE = "lk-jwt-service.livekit-key-file";
        LIVEKIT_AS_REGISTRATION_FILE = "/run/secrets/lk-jwt-service_as_registration";
      };
      description = ''
        Environment variables for configuring lk-jwt-service.
        The values here will be interpreted as systemd credentials and passed through LoadCredential if they start with a '/' or ImportCredential otherwise, allowing for encrypted credentials.
        Variables specified here take precedence over ones in `environment`.

        See <https://github.com/element-hq/lk-jwt-service/blob/main/docs/configuration.md> for available variables.
      '';
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr (lib.types.pathWith { inStore = false; });
      default = null;
      example = "/run/secrets/lk-jwt-service.env";
      description = ''
        Path to a file containing environment variables for lk-jwt-service. This file does not need to be accessible to the service user.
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
        inherit LoadCredential ImportCredential;
        EnvironmentFile = cfg.environmentFile;

        ExecStart = lib.getExe cfg.package;
        DynamicUser = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        PrivateDevices = true;
        PrivateMounts = true;
        PrivateUsers = true;
        CapabilityBoundingSet = "";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        ProtectHome = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
        Restart = "on-failure";
        RestartSec = 5;
        UMask = "0077";
      };
    };
  };
}
