# Non-module dependencies (`importApply`)
{
  formats,
  coreutils,
}:

# Service module
{
  lib,
  config,
  options,
  ...
}:
let
  inherit (lib)
    getExe'
    literalExpression
    literalMD
    mkOption
    optional
    optionals
    optionalString
    types
    ;

  cfg = config.coturn;

  formatArgs = {
    listsAsDuplicateKeys = true;
    mkKeyValue =
      name: value: if value == true then name else lib.generators.mkKeyValueDefault { } "=" name value;
  };

  settingsFormat = formats.keyValue formatArgs;

  configPath = config.configData."turnserver.conf".path;

  filteredSettings = lib.pipe cfg.settings [
    (lib.filterAttrs (_: v: v != null))
    (lib.mapAttrs (_: v: if lib.isList v then lib.filter (x: x != null) v else v))
  ];

  # The config file ends with this unterminated line so the secret can be
  # appended at runtime with coreutils only. coturn reads the last line
  # without a trailing newline and strips trailing whitespace.
  staticAuthSecretPrefix = "static-auth-secret=";

  # For alt-* ports, 0 means the main port plus one.
  isPrivilegedPort = port: port != null && port != 0 && port < 1024;

  needsNetBindService = lib.any (name: isPrivilegedPort cfg.settings.${name}) [
    "listening-port"
    "tls-listening-port"
    "alt-listening-port"
    "alt-tls-listening-port"
    "min-port"
    "tcp-proxy-port"
    "prometheus-port"
    "web-admin-port"
  ];

  inherit (config.systemd.lib) escapeSystemdExecArgs;
  escapedConfigPath = escapeSystemdExecArgs [ configPath ];

  runConfig = "%t/coturn-%N/turnserver.cfg";
in
{
  _class = "service";

  meta.maintainers = with lib.maintainers; [ moraxyc ];

  options.coturn = {
    package = mkOption {
      type = types.package;
      description = "Package to use for coturn.";
      defaultText = literalMD "The `coturn` package that provided this module.";
    };

    staticAuthSecretFile = mkOption {
      type = types.nullOr types.externalPath;
      default = null;
      example = "/run/secrets/coturn-auth-secret";
      description = ''
        Path to a file containing the static authentication secret for TURN REST API.
        Mutually exclusive with {option}`coturn.settings.static-auth-secret`.
        On systemd, the file is loaded via `LoadCredential` and substituted at startup
        without exposing the secret in the Nix store.
      '';
    };

    certFile = mkOption {
      type = types.nullOr types.externalPath;
      default = null;
      example = "/var/lib/acme/example.com/fullchain.pem";
      description = ''
        Path to the TLS certificate file in PEM format.
        Mutually exclusive with {option}`coturn.settings.cert`.
        On systemd, the file is loaded via `LoadCredential` so root-owned certificates
        (such as ACME certificates) remain readable under `DynamicUser`.
      '';
    };

    pkeyFile = mkOption {
      type = types.nullOr types.externalPath;
      default = null;
      example = "/var/lib/acme/example.com/key.pem";
      description = ''
        Path to the TLS private key file in PEM format.
        Mutually exclusive with {option}`coturn.settings.pkey`.
        On systemd, the file is loaded via `LoadCredential` so root-owned keys
        (such as ACME keys) remain readable under `DynamicUser`.
      '';
    };

    extraArgs = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Extra command-line arguments to pass to `turnserver`.";
    };

    settings = mkOption {
      default = { };
      description = ''
        Configuration for `turnserver.conf`.
        See {manpage}`turnserver(1)` and `turnserver.conf.default` for all supported options.
        Boolean `true` renders as a bare flag, `false` renders as `key=false`,
        and `null` values are omitted.
      '';
      example = literalExpression ''
        {
          realm = "turn.example.com";
          use-auth-secret = true;
          listening-ip = [ "203.0.113.42" ];
          fingerprint = true;
        }
      '';
      type = types.submodule {
        freeformType = settingsFormat.type;
        options = {
          listening-port = mkOption {
            type = types.port;
            default = 3478;
            description = "TURN listener port for UDP and TCP.";
          };

          tls-listening-port = mkOption {
            type = types.port;
            default = 5349;
            description = "TURN listener port for TLS and DTLS.";
          };

          alt-listening-port = mkOption {
            type = types.nullOr types.port;
            default = null;
            description = ''
              Alternative listening port for UDP and TCP listeners.
              When `null` or `0`, defaults to `listening-port + 1`.
            '';
          };

          alt-tls-listening-port = mkOption {
            type = types.nullOr types.port;
            default = null;
            description = ''
              Alternative listening port for TLS and DTLS listeners.
              When `null` or `0`, defaults to `tls-listening-port + 1`.
            '';
          };

          listening-ip = mkOption {
            type = types.listOf types.str;
            default = [ ];
            example = [
              "203.0.113.42"
              "2001:db8::42"
            ];
            description = ''
              Listener IP addresses of the relay server.
              When empty, `turnserver` listens on all available IPv4 and IPv6 addresses.
            '';
          };

          relay-ip = mkOption {
            type = types.listOf types.str;
            default = [ ];
            example = [
              "203.0.113.42"
              "2001:db8::42"
            ];
            description = "Local IP addresses used to relay packets to peers.";
          };

          min-port = mkOption {
            type = types.port;
            default = 49152;
            description = "Lower bound of UDP relay endpoints.";
          };

          max-port = mkOption {
            type = types.port;
            default = 65535;
            description = "Upper bound of UDP relay endpoints.";
          };

          tcp-proxy-port = mkOption {
            type = types.nullOr types.port;
            default = null;
            description = ''
              Port for connections from a TCP load balancer that uses the binary PROXY protocol.
              When `null`, this listener is disabled.
            '';
          };

          prometheus-port = mkOption {
            type = types.nullOr types.port;
            default = null;
            description = "Prometheus metrics port. When `null`, coturn uses its default of 9641.";
          };

          web-admin-port = mkOption {
            type = types.nullOr types.port;
            default = null;
            description = "Web admin server port. When `null`, coturn uses its default of 8080.";
          };

          realm = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "example.com";
            description = "Default realm used for long-term credentials or TURN REST API.";
          };

          static-auth-secret = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = ''
              Static authentication secret for TURN REST API.
              Prefer {option}`coturn.staticAuthSecretFile` to avoid storing secrets in the Nix store.
            '';
          };

          log-file = mkOption {
            type = types.nullOr types.str;
            default = "stdout";
            description = ''
              Log file destination. Defaults to `"stdout"` so logs go directly to the service manager
              without creating duplicate files under `/tmp`.
            '';
          };
        };
      };
    };
  };

  config = {
    assertions = [
      {
        assertion = cfg.staticAuthSecretFile != null -> cfg.settings.static-auth-secret == null;
        message = "coturn: `coturn.staticAuthSecretFile` and `coturn.settings.static-auth-secret` cannot be set at the same time.";
      }
      {
        assertion = cfg.certFile != null -> (cfg.settings.cert or null) == null;
        message = "coturn: `coturn.certFile` and `coturn.settings.cert` cannot be set at the same time.";
      }
      {
        assertion = cfg.pkeyFile != null -> (cfg.settings.pkey or null) == null;
        message = "coturn: `coturn.pkeyFile` and `coturn.settings.pkey` cannot be set at the same time.";
      }
      {
        assertion = !(options ? systemd) -> cfg.staticAuthSecretFile == null;
        message = "coturn: `coturn.staticAuthSecretFile` requires systemd `LoadCredential` and `ExecStartPre` support.";
      }
    ];

    configData."turnserver.conf".text =
      lib.generators.toKeyValue formatArgs filteredSettings
      + optionalString (cfg.staticAuthSecretFile != null) staticAuthSecretPrefix;

    notificationProtocol.systemd = true;

    process.argv = [
      (getExe' cfg.package "turnserver")
      "-c"
      configPath
    ]
    ++ optionals (cfg.certFile != null) [
      "--cert"
      cfg.certFile
    ]
    ++ optionals (cfg.pkeyFile != null) [
      "--pkey"
      cfg.pkeyFile
    ]
    ++ cfg.extraArgs;
  }
  // lib.optionalAttrs (options ? systemd) {
    systemd.mainExecStart = lib.concatStringsSep " " (
      [
        (escapeSystemdExecArgs [ (getExe' cfg.package "turnserver") ])
        "-c"
        (if cfg.staticAuthSecretFile != null then runConfig else escapedConfigPath)
      ]
      ++ optional (cfg.certFile != null) "--cert \${CREDENTIALS_DIRECTORY}/cert.pem"
      ++ optional (cfg.pkeyFile != null) "--pkey \${CREDENTIALS_DIRECTORY}/pkey.pem"
      ++ optional ((cfg.settings.pidfile or null) == null) "--pidfile %t/coturn-%N/turnserver.pid"
      ++ optional (cfg.extraArgs != [ ]) (escapeSystemdExecArgs cfg.extraArgs)
    );

    systemd.service = {
      description = "coturn TURN server";
      documentation = [
        "man:coturn(1)"
        "man:turnadmin(1)"
        "man:turnserver(1)"
      ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      restartTriggers = [ config.configData."turnserver.conf".source ];

      serviceConfig = {
        RuntimeDirectory = "coturn-%N";
        RuntimeDirectoryMode = "0700";

        ExecStartPre = optionals (cfg.staticAuthSecretFile != null) [
          "${getExe' coreutils "install"} -m 0600 ${escapedConfigPath} ${runConfig}"
          "${getExe' coreutils "dd"} if=\${CREDENTIALS_DIRECTORY}/static-auth-secret of=${runConfig} oflag=append conv=notrunc status=none"
        ];

        LoadCredential =
          optional (cfg.staticAuthSecretFile != null) "static-auth-secret:${cfg.staticAuthSecretFile}"
          ++ optional (cfg.certFile != null) "cert.pem:${cfg.certFile}"
          ++ optional (cfg.pkeyFile != null) "pkey.pem:${cfg.pkeyFile}";

        # Hardening
        DynamicUser = true;
        AmbientCapabilities = if needsNetBindService then [ "CAP_NET_BIND_SERVICE" ] else [ "" ];
        CapabilityBoundingSet = if needsNetBindService then [ "CAP_NET_BIND_SERVICE" ] else [ "" ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        PrivateUsers = !needsNetBindService;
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
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ]
        ++ optionals (cfg.settings.listening-ip == [ ]) [
          # only used for interface discovery when no listening ips are configured
          "AF_NETLINK"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
        UMask = "0077";
      };
    };
  };
}
