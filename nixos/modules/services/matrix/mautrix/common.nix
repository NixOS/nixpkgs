{ lib, pkgs }:
let
  format = pkgs.formats.json { };

  logging = {
    min_level = "info";
    writers = [
      {
        type = "stdout";
        format = "pretty-colored";
        time_format = " ";
      }
    ];
  };

  sandbox = {
    CapabilityBoundingSet = "";
    LockPersonality = true;
    NoNewPrivileges = true;
    PrivateDevices = true;
    PrivateTmp = true;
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
    RestrictAddressFamilies = [ "AF_UNIX" ];
    RestrictNamespaces = true;
    RestrictRealtime = true;
    RestrictSUIDSGID = true;
    SystemCallArchitectures = "native";
    SystemCallErrorNumber = "EPERM";
    SystemCallFilter = [ "@system-service" ];
    UMask = "0077";
  };

  substituteConfig = pkgs.writers.writePython3Bin "mautrix-substitute-config" { } (
    builtins.readFile ./substitute-config.py
  );

  generateRegistration = pkgs.writeShellApplication {
    name = "mautrix-generate-registration";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.yq
      substituteConfig
    ];
    text = builtins.readFile ./generate-registration.sh;
  };

  resolveDataDir =
    dataDir:
    lib.removeSuffix "/" (if lib.hasPrefix "/" dataDir then dataDir else "/var/lib/${dataDir}");

  pathsOverlap = a: b: lib.hasPrefix "${a}/" "${b}/" || lib.hasPrefix "${b}/" "${a}/";

  enabledDataDirs =
    services:
    let
      bridges = [
        "discord"
        "signal"
        "telegram"
        "whatsapp"
      ];
      dirs = cfg: lib.optional cfg.enable (resolveDataDir cfg.dataDir);
    in
    lib.concatMap (name: dirs services."mautrix-${name}") bridges
    ++ lib.concatMap dirs (lib.attrValues services.mautrix-meta.instances);

  formatHost = host: if lib.hasInfix ":" host && !(lib.hasPrefix "[" host) then "[${host}]" else host;

  connectHost =
    rawHost:
    let
      host = lib.removePrefix "[" (lib.removeSuffix "]" rawHost);
    in
    if host == "" || host == "0.0.0.0" then
      "127.0.0.1"
    else if host == "::" then
      "[::1]"
    else
      formatHost host;

  defaultDependencies =
    nixosConfig:
    lib.optional nixosConfig.services.matrix-synapse.enable nixosConfig.services.matrix-synapse.serviceUnit
    ++ lib.optional nixosConfig.services.matrix-conduit.enable "conduit.service"
    ++ lib.optional nixosConfig.services.dendrite.enable "dendrite.service";

  defaultHomeserverSettings =
    nixosConfig:
    if nixosConfig.services.matrix-synapse.enable then
      let
        synapse = nixosConfig.services.matrix-synapse;
        # A worker may serve only some client routes. TLS endpoints need a
        # certificate name and UNIX sockets generally sit behind a proxy.
        localUrls = lib.unique (
          lib.concatMap (
            l:
            if
              l.type != "http"
              || l.port == null
              || l.bind_addresses == null
              || l.tls == true
              || !lib.any (r: lib.elem "client" r.names) l.resources
            then
              [ ]
            else
              let
                hosts = map connectHost l.bind_addresses;
                host = lib.findFirst (h: lib.elem h hosts) null [
                  "127.0.0.1"
                  "[::1]"
                ];
              in
              lib.optional (host != null) "http://${host}:${toString l.port}"
          ) synapse.settings.listeners
        );
      in
      {
        domain = lib.mkDefault synapse.settings.server_name;
      }
      // lib.optionalAttrs (synapse.workers == { } && lib.length localUrls == 1) {
        address = lib.mkDefault (lib.head localUrls);
      }
    else
      lib.optionalAttrs nixosConfig.services.matrix-conduit.enable {
        domain = lib.mkDefault nixosConfig.services.matrix-conduit.settings.global.server_name;
        address = lib.mkDefault "http://${
          connectHost (nixosConfig.services.matrix-conduit.settings.global.address or "127.0.0.1")
        }:${toString nixosConfig.services.matrix-conduit.settings.global.port}";
      };

  mkBridgeOptions =
    {
      nixosConfig,
      bridgeCfg,
      name,
      serviceName ? "mautrix-${name}",
      registrationName ? name,
      secretPrefix ? lib.toUpper registrationName,
      schema ? "bridgev2",
      description,
      packageOption ? lib.mkPackageOption pkgs "mautrix-${name}" { },
      defaultDataDir ? "/var/lib/${serviceName}",
      defaultDataDirText ? lib.literalExpression ''"${defaultDataDir}"'',
      allowRelativeDataDir ? false,
      defaultSettings ? { },
      settingsDescription,
      settingsExample ? null,
      settingsDefaultText ? null,
    }:
    let
      dataDir = resolveDataDir bridgeCfg.dataDir;
      database = {
        type = "sqlite3-fk-wal";
        uri = "file:${dataDir}/mautrix-${registrationName}.db?_txlock=immediate";
      };
      appserviceHost =
        let
          host = lib.removePrefix "[" (lib.removeSuffix "]" bridgeCfg.settings.appservice.hostname);
        in
        # Dual-stack wildcards ([::]) accept IPv4 loopback, and Synapse's HTTP client
        # rejects IPv6 literal hostnames in appservice URLs.
        if
          lib.elem host [
            ""
            "0.0.0.0"
            "::"
          ]
        then
          "127.0.0.1"
        else
          formatHost host;
      baseAppservice = {
        hostname = "127.0.0.1";
        address = "http://${appserviceHost}:${toString bridgeCfg.settings.appservice.port}";
        as_token = "";
        hs_token = "";
      };
      schemaDefaults =
        if schema == "bridgev2" then
          {
            inherit database logging;
            appservice = baseAppservice;
            double_puppet = {
              servers = { };
              secrets = { };
            };
            # The historical double-puppeting variables are not upstream config keys.
            env_config_prefix = null;
            # Never regenerate these keys on every service start.
            encryption.pickle_key = "";
            provisioning.shared_secret = "";
            public_media.signing_key = "";
            direct_media.server_key = "";
          }
        else
          {
            inherit logging;
            appservice = baseAppservice // {
              inherit database;
            };
          };
      defaults = lib.recursiveUpdate schemaDefaults defaultSettings;
    in
    {
      enable = lib.mkEnableOption description;

      package = packageOption;

      dataDir = lib.mkOption {
        type = if allowRelativeDataDir then lib.types.str else lib.types.strMatching "/.+";
        default = defaultDataDir;
        defaultText = defaultDataDirText;
        description = ''
          Absolute path to the directory where the bridge stores its database
          and runtime configuration.

          If you override the default path, create a dedicated directory owned
          by the bridge user (`${serviceName}`) before starting the service.
          The module does not change the owner or permissions of a custom path.
          Do not use symlinks, whitespace, or systemd specifiers in this path.
        '';
      };

      registrationFile = lib.mkOption {
        type = lib.types.path;
        readOnly = true;
        default = "/var/lib/mautrix-registrations/${serviceName}/registration.yaml";
        defaultText = lib.literalMD "`/var/lib/mautrix-registrations/${serviceName}/registration.yaml`";
        description = "Generated application-service registration file to install on the homeserver.";
      };

      legacySenderLocalpart = lib.mkOption {
        type = lib.types.nullOr (lib.types.strMatching "[a-zA-Z0-9._~/-]+");
        default = null;
        description = ''
          A verified `sender_localpart` to retain when importing a legacy
          appservice registration. Set this only if you know the original
          sender from a trusted copy of the registration. The import fails if
          the legacy value does not match. By default, the first generated
          registration has a fresh sender; subsequent generations retain it.
        '';
      };

      serviceUnit = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        default = "${serviceName}.service";
        description = "Systemd bridge unit for other services to depend on.";
      };

      registrationServiceUnit = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        default = "${serviceName}-registration.service";
        description = "Systemd unit that prepares the runtime configuration and application-service registration.";
      };

      settings = lib.mkOption (
        {
          type = format.type;
          default = { };
          # An explicit access policy replaces the default as a whole; merging
          # individual entries would silently retain the wildcard relay grant.
          apply = lib.recursiveUpdateUntil (
            path: lhs: rhs:
            path == [
              "bridge"
              "permissions"
            ]
            || !(builtins.isAttrs lhs && builtins.isAttrs rhs)
          ) defaults;
          description = settingsDescription;
        }
        // lib.optionalAttrs (settingsDefaultText != null) { defaultText = settingsDefaultText; }
        // lib.optionalAttrs (settingsExample != null) { example = settingsExample; }
      );

      environmentFiles = lib.mkOption {
        type = lib.types.listOf lib.types.path;
        default = [ ];
        description = ''
          Files containing systemd environment assignments, loaded in order
          by the registration service. Supply these files yourself or use paths
          provided by your secret manager. The module does not create the files
          or require a particular directory. Used for secret substitution:
          references such as `$VARIABLE` and `''${VARIABLE}` inside string values
          of `settings` are expanded (`$$` produces a literal `$`, and a `json::`
          prefix parses the substituted value as JSON).

          Setting `MAUTRIX_${secretPrefix}_BRIDGE_LOGIN_SHARED_SECRET` (or
          `MAUTRIX_BRIDGE_LOGIN_SHARED_SECRET` as a fallback) configures the
          double-puppeting shared secret for `settings.homeserver.domain`.

          To rotate application-service tokens, reference variables from
          `settings.appservice.as_token` and `settings.appservice.hs_token`.
          After updating the environment file, stop `${serviceName}.service`
          and restart `${serviceName}-registration.service`. Once registration
          succeeds, restart the homeserver to load the new tokens, then start
          the bridge. For Synapse with workers, restart `matrix-synapse.target`.
          For an external homeserver, install the new `registrationFile` there
          before restarting it.
        ''
        + lib.optionalString (schema == "bridgev2") ''

          To use the bridge's native environment overrides without referencing
          each variable in `settings`, set `settings.env_config_prefix` to a
          distinct prefix such as `"BRIDGECFG_"`. For example,
          `BRIDGECFG_APPSERVICE__PORT` then sets `appservice.port`. The bridge
          interprets every variable with that prefix as a configuration key.
          Native overrides for `appservice.as_token` and `appservice.hs_token`
          (including the `_FILE` form) are not supported. Use substitution for
          these tokens so Synapse and the bridge use the same credentials.
          This opt-in also loads the entire environment file into the bridge
          process, where its children can inherit it. Prefer substitution if you
          do not need native overrides.
        '';
      };

      environmentFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Deprecated: use `environmentFiles` instead.
          File containing systemd environment assignments for secret substitution.
        '';
      };

      serviceDependencies = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = defaultDependencies nixosConfig;
        defaultText = lib.literalMD "The enabled local Matrix homeserver units.";
        description = "Systemd units to want and wait for before starting the bridge, but not registration generation.";
      };

      registerToSynapse = lib.mkOption {
        type = lib.types.bool;
        default = nixosConfig.services.matrix-synapse.enable;
        defaultText = lib.literalExpression "config.services.matrix-synapse.enable";
        description = ''
          Whether to add the bridge's application-service registration file to
          `services.matrix-synapse.settings.app_service_config_files` and order
          registration generation before Synapse starts.
        '';
      };

      rateLimited = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the application service registration should be rate-limited by the homeserver.";
      };
    };

  mkInstanceData =
    {
      nixosConfig,
      bridgeCfg,
      name,
      serviceName ? "mautrix-${name}",
      registrationName ? name,
      secretPrefix ? lib.toUpper registrationName,
      schema ? "bridgev2",
      executable ? "mautrix-${name}",
      description,
      optionPath ? "services.${serviceName}",
      extraPackages ? [ ],
      extraAssertions ? [ ],
      extraWarnings ? [ ],
    }:
    let
      unit = serviceName;
      registrationUnit = "${unit}-registration.service";
      registrar = "mxreg-${lib.removePrefix "mautrix-" unit}";
      registrationDir = dirOf bridgeCfg.registrationFile;
      legacyRegistration = "${dataDir}/${registrationName}-registration.yaml";
      importUnit = "${unit}-import-registration";
      dataDir = resolveDataDir bridgeCfg.dataDir;
      managedDataDir = dataDir == "/var/lib/${unit}";
      settingsFile = "${dataDir}/config.yaml";
      configFile = format.generate "${unit}.json" bridgeCfg.settings;
      envFiles =
        lib.optional (bridgeCfg.environmentFile != null) bridgeCfg.environmentFile
        ++ bridgeCfg.environmentFiles;
      envConfigPrefix = bridgeCfg.settings.env_config_prefix or null;
      useNativeEnvironment = schema == "bridgev2" && envConfigPrefix != null && envConfigPrefix != "";
      executablePath = lib.getExe' bridgeCfg.package executable;
      commonServiceConfig =
        sandbox
        // {
          User = unit;
          Group = unit;
          WorkingDirectory = dataDir;
          RestrictAddressFamilies = [
            "AF_UNIX"
            "AF_INET"
            "AF_INET6"
          ];
          SystemCallFilter = [
            "@system-service"
            "~@resources"
            "~@privileged"
          ];
        }
        // (
          if managedDataDir then
            {
              StateDirectory = unit;
              StateDirectoryMode = "0750";
            }
          else
            {
              ReadWritePaths = [ dataDir ];
            }
        );
    in
    {
      inherit unit registrationUnit registrar;
      inherit (bridgeCfg) registrationFile;
      registerToSynapse = bridgeCfg.registerToSynapse && nixosConfig.services.matrix-synapse.enable;

      assertions = [
        {
          assertion =
            schema != "bridgev2"
            || (bridgeCfg.settings.encryption.allow or false) != true
            || useNativeEnvironment
            || (
              builtins.isString bridgeCfg.settings.encryption.pickle_key
              && !(lib.elem bridgeCfg.settings.encryption.pickle_key [
                ""
                "generate"
              ])
            );
          message =
            "${optionPath}: encrypted bridges require a persistent settings.encryption.pickle_key. Reference a secret from environmentFiles; for an existing database, reuse the original key."
            +
              lib.optionalString (registrationName == "meta")
                " If this instance used the old Meta module default, reuse \"mautrix.bridge.e2ee\" for that existing database only."
            +
              lib.optionalString (registrationName == "telegram")
                " If you migrated from Python, use the key in the configuration written by the intermediate Go release.";
        }
        {
          assertion = builtins.match "[a-zA-Z0-9_-]+" unit != null && builtins.stringLength unit <= 31;
          message = "${optionPath}: service/user name '${unit}' must be a valid system user name (at most 31 characters).";
        }
        {
          assertion =
            bridgeCfg.settings.homeserver.domain or "" != ""
            && bridgeCfg.settings.homeserver.address or "" != "";
          message = "${optionPath}.settings.homeserver.{address,domain} must be set. For Synapse with workers, TLS, a UNIX socket or multiple local client endpoints, set address to the client API URL.";
        }
        {
          assertion = bridgeCfg.settings.bridge.permissions or { } != { };
          message = "${optionPath}.settings.bridge.permissions must not be empty.";
        }
        {
          assertion =
            useNativeEnvironment
            || !(bridgeCfg.settings.public_media.enabled or false)
            || (bridgeCfg.settings.public_media.signing_key or "") != "";
          message = "${optionPath}.settings.public_media.signing_key must be configured when public_media is enabled.";
        }
        {
          assertion =
            useNativeEnvironment
            || !(bridgeCfg.settings.direct_media.enabled or false)
            || (bridgeCfg.settings.direct_media.server_key or "") != "";
          message = "${optionPath}.settings.direct_media.server_key must be configured when direct_media is enabled.";
        }
        {
          assertion = !bridgeCfg.registerToSynapse || nixosConfig.services.matrix-synapse.enable;
          message = "${optionPath}.registerToSynapse requires services.matrix-synapse.enable.";
        }
        {
          assertion =
            builtins.match "/([-a-zA-Z0-9._]+/)+[-a-zA-Z0-9._]+" dataDir != null
            && !(pathsOverlap dataDir "/var/lib/mautrix-registrations")
            && (unit == "mautrix-discord" || !(pathsOverlap dataDir "/var/lib/mautrix-discord"))
            && !lib.any (
              part:
              lib.elem part [
                "."
                ".."
              ]
            ) (lib.splitString "/" dataDir);
          message = "${optionPath}.dataDir must be a dedicated absolute path with at least two components, using letters, digits, dots, underscores or hyphens, outside other bridges' reserved state.";
        }
        {
          assertion =
            lib.length (lib.filter (pathsOverlap dataDir) (enabledDataDirs nixosConfig.services)) == 1;
          message = "${optionPath}.dataDir must not coincide with or contain another enabled Mautrix bridge's data directory, or be contained in one.";
        }
      ]
      ++ extraAssertions;

      warnings =
        lib.optional (
          bridgeCfg.environmentFile != null
        ) "${optionPath}.environmentFile is deprecated; use ${optionPath}.environmentFiles instead."
        ++
          lib.optional (!lib.hasPrefix "/" bridgeCfg.dataDir)
            "${optionPath}.dataDir should be an absolute path (e.g. \"/var/lib/${bridgeCfg.dataDir}\"); relative paths are deprecated."
        ++ extraWarnings;

      user = {
        ${registrar} = {
          isSystemUser = true;
          group = registrar;
          description = "${description} registration generator";
        };
        ${unit} = {
          isSystemUser = true;
          group = unit;
          home = dataDir;
          description = "${description} user";
        };
      };

      group = {
        ${unit} = { };
        ${registrar} = { };
      };

      services = {
        # Read old files as their original owner, never as root. On subsequent
        # boots the registrar's own copy is authoritative.
        ${importUnit} = {
          description = "Import the legacy ${description} registration";
          unitConfig.ConditionPathExists = [
            "!${bridgeCfg.registrationFile}"
            legacyRegistration
          ];
          serviceConfig = sandbox // {
            Type = "oneshot";
            RemainAfterExit = true;
            User = unit;
            Group = registrar;
            SupplementaryGroups = [ unit ];
            RuntimeDirectory = importUnit;
            RuntimeDirectoryMode = "0750";
            ExecStart = lib.escapeShellArgs [
              "${pkgs.coreutils}/bin/install"
              "-m0640"
              legacyRegistration
              "/run/${importUnit}/registration.yaml"
            ];
          };
        };
        "${unit}-registration" = {
          description = "Prepare ${description} configuration and registration";
          requires = [ "${importUnit}.service" ];
          after = [ "${importUnit}.service" ];
          restartTriggers = [ configFile ];
          serviceConfig = sandbox // {
            User = registrar;
            # Only the daemon reads the rendered config; only the registration
            # gets the reader group shared with Synapse.
            Group = unit;
            SupplementaryGroups = [ registrar ];
            StateDirectory = lib.removePrefix "/var/lib/" registrationDir;
            StateDirectoryMode = "0711";
            WorkingDirectory = registrationDir;
            EnvironmentFile = envFiles;
            Type = "oneshot";
            RemainAfterExit = true;
            PrivateNetwork = true;
            PrivateUsers = "full";
            ExecStart = lib.escapeShellArgs [
              (lib.getExe generateRegistration)
              configFile
              (toString bridgeCfg.registrationFile)
              executablePath
              schema
              secretPrefix
              (lib.boolToString bridgeCfg.rateLimited)
              "/run/${importUnit}/registration.yaml"
              registrar
              (if bridgeCfg.legacySenderLocalpart == null then "" else bridgeCfg.legacySenderLocalpart)
            ];
          };
        };

        ${unit} = {
          inherit description;
          wantedBy = [ "multi-user.target" ];
          requires = [ registrationUnit ];
          wants = [
            "network-online.target"
          ]
          ++ bridgeCfg.serviceDependencies;
          after = [
            "network-online.target"
            registrationUnit
          ]
          ++ bridgeCfg.serviceDependencies;
          path = [
            pkgs.ffmpeg-headless
          ]
          ++ extraPackages;
          environment.HOME = dataDir;
          preStart = ''
            if [ "$(realpath -e -- ${lib.escapeShellArg dataDir})" != ${lib.escapeShellArg dataDir} ] \
              || [ ! -O . ]; then
              printf '%s\n' ${lib.escapeShellArg "Use a real directory owned by ${unit} for dataDir: ${dataDir}"} >&2
              exit 1
            fi
          ''
          + lib.optionalString useNativeEnvironment ''
            ${lib.getExe pkgs.yq} -c . ${lib.escapeShellArg "${registrationDir}/config.yaml"} \
              | ${lib.getExe substituteConfig} --validate ${lib.escapeShellArg schema}
          ''
          + ''
            install -m0600 ${lib.escapeShellArg "${registrationDir}/config.yaml"} config.yaml.new
            mv -T config.yaml.new config.yaml
          '';
          restartTriggers = [ configFile ];
          serviceConfig = commonServiceConfig // {
            EnvironmentFile = lib.mkIf useNativeEnvironment envFiles;
            Type = "simple";
            PrivateUsers = true;
            MemoryDenyWriteExecute = true;
            Restart = "on-failure";
            RestartSec = "30s";
            ExecStart = lib.escapeShellArgs [
              executablePath
              "--config=${settingsFile}"
            ];
          };
        };
      };
    };

  mkBridgesConfig =
    instances:
    let
      built = map mkInstanceData instances;
      registered = lib.filter (b: b.registerToSynapse) built;
    in
    {
      assertions = lib.concatMap (b: b.assertions) built;
      warnings = lib.concatMap (b: b.warnings) built;
      users.users =
        lib.foldl' (acc: b: acc // b.user) { } built
        // lib.optionalAttrs (registered != [ ]) {
          matrix-synapse.extraGroups = map (b: b.registrar) registered;
        };
      users.groups = lib.foldl' (acc: b: acc // b.group) { } built;
      services.matrix-synapse = lib.mkIf (registered != [ ]) {
        settings.app_service_config_files = map (b: b.registrationFile) registered;
      };
      systemd.services = lib.mkMerge (
        [
          {
            # Workers require the main process, so this also orders worker startup.
            matrix-synapse = lib.mkIf (registered != [ ]) {
              wants = map (b: b.registrationUnit) registered;
              after = map (b: b.registrationUnit) registered;
              # Each bridge module contributes its own condition.
              serviceConfig.ExecCondition = [
                (pkgs.writeShellScript "mautrix-check-registrations" ''
                  for registration in ${lib.escapeShellArgs (map (b: b.registrationFile) registered)}; do
                    if [ ! -r "$registration" ] || [ ! -s "$registration" ]; then
                      printf 'Mautrix registration file %s is missing, empty, or unreadable. Check the corresponding registration service before starting Synapse.\n' "$registration" >&2
                      exit 1
                    fi
                  done
                '')
              ];
            };
          }
        ]
        ++ map (b: b.services) built
      );
    };

  mkBridge =
    {
      nixosConfig,
      name,
      serviceName ? "mautrix-${name}",
      registrationName ? name,
      secretPrefix ? lib.toUpper registrationName,
      schema ? "bridgev2",
      executable ? "mautrix-${name}",
      description,
      packageOption ? lib.mkPackageOption pkgs "mautrix-${name}" { },
      defaultDataDir ? "/var/lib/${serviceName}",
      defaultDataDirText ? lib.literalExpression ''"${defaultDataDir}"'',
      allowRelativeDataDir ? false,
      defaultSettings ? { },
      settingsDescription,
      settingsExample ? null,
      settingsDefaultText ? null,
      extraPackages ? [ ],
      extraAssertions ? [ ],
      extraWarnings ? [ ],
      meta,
    }:
    let
      bridgeCfg = nixosConfig.services.${serviceName};
    in
    {
      options.services.${serviceName} = mkBridgeOptions {
        inherit
          nixosConfig
          bridgeCfg
          name
          serviceName
          registrationName
          secretPrefix
          schema
          description
          packageOption
          defaultDataDir
          defaultDataDirText
          allowRelativeDataDir
          defaultSettings
          settingsDescription
          settingsExample
          settingsDefaultText
          ;
      };

      config = lib.mkIf bridgeCfg.enable (
        lib.mkMerge [
          {
            services.${serviceName}.settings.homeserver = defaultHomeserverSettings nixosConfig;
          }
          (mkBridgesConfig [
            {
              inherit
                nixosConfig
                bridgeCfg
                name
                serviceName
                registrationName
                secretPrefix
                schema
                executable
                description
                extraPackages
                extraAssertions
                extraWarnings
                ;
            }
          ])
        ]
      );

      inherit meta;
    };
in
{
  inherit
    defaultDependencies
    defaultHomeserverSettings
    format
    logging
    mkBridge
    mkBridgesConfig
    mkBridgeOptions
    resolveDataDir
    ;
}
