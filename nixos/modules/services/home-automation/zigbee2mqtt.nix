{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.zigbee2mqtt;

  format = pkgs.formats.yaml { };

  # The instance named "default" keeps the historical names, so that
  # existing setups (whether they use the top-level options or
  # migrate to `instances.default`) keep the same systemd unit.
  unitName = name: if name == "default" then "zigbee2mqtt" else "zigbee2mqtt-${name}";

  defaultDataDir =
    name: if name == "default" then "/var/lib/zigbee2mqtt" else "/var/lib/zigbee2mqtt-${name}";

  defaultAccountName = name: if name == "default" then "zigbee2mqtt" else "zigbee2mqtt-${name}";

  # Instance names end up in unit names, user names and data directory paths.
  # Keep them free of characters that would need escaping there.
  validInstanceName = name: builtins.match "[a-zA-Z0-9]([a-zA-Z0-9_-]*[a-zA-Z0-9])?" name != null;

  normalizePathString = path: if path == "/" then path else lib.removeSuffix "/" path;

  dataDirStringOf = instance: normalizePathString (toString instance.dataDir);

  instanceModule =
    { name, ... }:
    {
      options = {
        enable = lib.mkEnableOption "zigbee2mqtt instance";

        package = lib.mkPackageOption pkgs "zigbee2mqtt" { };

        dataDir = lib.mkOption {
          description = ''
            Zigbee2mqtt data directory for the instance.

            Outside `/var/lib`, the default user account creates the directory as its home directory.
            Outside `/var/lib`, create the directory yourself before you set a custom user.
          '';
          default = defaultDataDir name;
          type = lib.types.path;
        };

        user = lib.mkOption {
          type = lib.types.str;
          default = defaultAccountName name;
          description = ''
            User account for the instance.

            Leave the default to let the module create the account.
            Define a custom user in {option}`users.users.<name>` before you set the option.
          '';
        };

        group = lib.mkOption {
          type = lib.types.str;
          default = defaultAccountName name;
          description = ''
            Group for the instance.

            Leave the default to let the module create the group.
            Define a custom group in {option}`users.groups.<name>` before you set the option.
          '';
        };

        settings = lib.mkOption {
          type = format.type;
          default = { };
          example = lib.literalExpression ''
            {
              homeassistant.enabled = config.services.home-assistant.enable;
              permit_join = true;
              serial = {
                port = "/dev/ttyACM1";
              };
            }
          '';
          description = ''
            Your {file}`configuration.yaml` as a Nix attribute set.
            Check the [zigbee2mqtt configuration documentation](https://www.zigbee2mqtt.io/information/configuration.html)
            for possible options.
          '';
        };
      };

      # preset config values
      config.settings = {
        homeassistant.enabled = lib.mkDefault config.services.home-assistant.enable;
        permit_join = lib.mkDefault false;
        mqtt = {
          base_topic = lib.mkDefault "zigbee2mqtt";
          server = lib.mkDefault "mqtt://localhost:1883";
        };
        serial.port = lib.mkDefault "/dev/ttyACM0";
        # reference device/group configuration, that is kept in a separate file
        # to prevent it being overwritten in the units ExecStartPre script
        devices = lib.mkDefault "devices.yaml";
        groups = lib.mkDefault "groups.yaml";
      };
    };

  mkService =
    name: instance:
    let
      configFile = format.generate "${unitName name}.yaml" instance.settings;
      serialPort =
        let
          port = instance.settings.serial.port or null;
        in
        if lib.isString port then port else null;
      dataDirString = dataDirStringOf instance;
      inStateDir = lib.hasPrefix "/var/lib/" dataDirString;
      # Escape single quotes in the data directory path for the
      # single-quoted argument in ExecStartPre below.
      escapedDataDir = lib.replaceStrings [ "'" ] [ "'\\''" ] (toString instance.dataDir);
    in
    lib.nameValuePair (unitName name) {
      description = "Zigbee2mqtt Service${lib.optionalString (name != "default") " (${name})"}";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      environment.ZIGBEE2MQTT_DATA = instance.dataDir;
      serviceConfig = {
        ExecStartPre = "${lib.getExe' pkgs.coreutils "cp"} --no-preserve=mode ${configFile} '${escapedDataDir}/configuration.yaml'";
        ExecStart = "${instance.package}/bin/zigbee2mqtt";
        User = instance.user;
        Group = instance.group;
        WorkingDirectory = instance.dataDir;
        # Only data directories below /var/lib can be created by systemd.
        # For data directories elsewhere, the directory is created as the
        # home directory of the instance's default user account (when this
        # module creates it), or must be created by the user themselves
        # when using a custom existing user.
        StateDirectory = lib.mkIf inStateDir (lib.removePrefix "/var/lib/" dataDirString);
        StateDirectoryMode = lib.mkIf inStateDir "0700";
        Restart = "on-failure";
        RestartSec = 10;

        # Hardening
        CapabilityBoundingSet = "";
        DeviceAllow = lib.optionals (serialPort != null && lib.hasPrefix "/" serialPort) [ serialPort ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = false;
        NoNewPrivileges = true;
        PrivateDevices = false; # prevents access to /dev/serial, because it is set 0700 root:root
        PrivateUsers = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProcSubset = "pid";
        ProtectSystem = "strict";
        ReadWritePaths = instance.dataDir;
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SupplementaryGroups = [
          "dialout"
        ];
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service @pkey"
          "~@privileged @resources"
          "@chown"
        ];
        UMask = "0077";
      };
    };

  enabledInstances = lib.filterAttrs (_: instance: instance.enable) cfg.instances;

  duplicateValues =
    getValue:
    let
      byValue = lib.groupBy (
        instance:
        let
          value = getValue instance;
        in
        if value == null || lib.isAttrs value || lib.isList value then "" else toString value
      ) (lib.attrValues enabledInstances);
    in
    lib.filter (value: value != "" && builtins.length byValue.${value} > 1) (lib.attrNames byValue);

  duplicatedSerialPorts = duplicateValues (instance: instance.settings.serial.port or null);
  duplicatedBaseTopics = duplicateValues (instance: instance.settings.mqtt.base_topic or null);
  duplicatedDataDirs = duplicateValues (instance: dataDirStringOf instance);

  legacyOptionsUsed =
    cfg.enable
    || cfg.settings != { }
    || normalizePathString (toString cfg.dataDir) != "/var/lib/zigbee2mqtt"
    || (cfg.package.drvPath or "") != (pkgs.zigbee2mqtt.drvPath or "");

  legacySettings =
    let
      wrapLeaves =
        value: if lib.isAttrs value then lib.mapAttrs (_: wrapLeaves) value else lib.mkOverride 900 value;
    in
    wrapLeaves cfg.settings;

in
{
  meta.maintainers = with lib.maintainers; [ hexa ];

  imports = [
    (lib.mkRemovedOptionModule [
      "services"
      "zigbee2mqtt"
      "config"
    ] "The option services.zigbee2mqtt.config was renamed to services.zigbee2mqtt.settings.")
  ];

  options.services.zigbee2mqtt = {
    enable = lib.mkEnableOption "zigbee2mqtt service" // {
      description = ''
        Whether to enable zigbee2mqtt service.

        Deprecated. Use {option}`services.zigbee2mqtt.instances.default.enable`.
        The top-level option configures the `default` instance.
      '';
    };

    package = lib.mkPackageOption pkgs "zigbee2mqtt" {
      extraDescription = ''
        Deprecated. Use {option}`services.zigbee2mqtt.instances.default.package`.
        The top-level option configures the `default` instance.
      '';
    };

    dataDir = lib.mkOption {
      description = ''
        Zigbee2mqtt data directory.

        Deprecated. Use {option}`services.zigbee2mqtt.instances.default.dataDir`.
        The top-level option configures the `default` instance.
      '';
      default = "/var/lib/zigbee2mqtt";
      type = lib.types.path;
    };

    settings = lib.mkOption {
      type = format.type;
      default = { };
      example = lib.literalExpression ''
        {
          homeassistant.enabled = config.services.home-assistant.enable;
          permit_join = true;
          serial = {
            port = "/dev/ttyACM1";
          };
        }
      '';
      description = ''
        Your {file}`configuration.yaml` as a Nix attribute set.
        Check the [zigbee2mqtt configuration documentation](https://www.zigbee2mqtt.io/information/configuration.html)
        for possible options.

        Deprecated. Use {option}`services.zigbee2mqtt.instances.default.settings`.
        The top-level option configures the `default` instance.
      '';
    };

    instances = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule instanceModule);
      default = { };
      example = lib.literalExpression ''
        {
          first = {
            enable = true;
            settings.serial.port = "/dev/ttyACM0";
          };
          second = {
            enable = true;
            settings.mqtt.base_topic = "zigbee2mqtt-second";
            settings.serial.port = "/dev/ttyACM1";
          };
        }
      '';
      description = ''
        Attribute set of zigbee2mqtt instances.
        Each enabled instance runs as a separate systemd service.
        Each enabled instance uses a separate data directory and user account.

        The `default` instance runs as the `zigbee2mqtt` service.
        The `default` instance uses `/var/lib/zigbee2mqtt` and the `zigbee2mqtt` user and group by default.
        Every other instance runs as `zigbee2mqtt-<name>` by default.
        Every other instance uses `/var/lib/zigbee2mqtt-<name>` and the `zigbee2mqtt-<name>` user and group by default.

        Top-level options are deprecated.
        Top-level options (`enable`, `package`, `dataDir`, `settings`) configure the `default` instance.
        Set `instances.default` options to override top-level options.
      '';
    };
  };

  config = {
    # Backwards compatibility: the top-level options configure the
    # "default" instance. They are aliased at priority 900: stronger than
    # the per-instance preset defaults (mkDefault, priority 1000) and the
    # instance option defaults (1500), but weaker than an explicitly set
    # `instances.default` option (priority 100).
    services.zigbee2mqtt.instances.default = lib.mkIf legacyOptionsUsed {
      enable = lib.mkOverride 900 cfg.enable;
      package = lib.mkOverride 900 cfg.package;
      dataDir = lib.mkOverride 900 cfg.dataDir;
      settings = legacySettings;
    };

    warnings = lib.optional legacyOptionsUsed ''
      Top-level zigbee2mqtt options (enable, package, dataDir, settings) are deprecated.
      Top-level options configure the "default" instance.
      Use services.zigbee2mqtt.instances.<name> instead.
    '';

    assertions =
      lib.mapAttrsToList (name: _instance: {
        assertion = validInstanceName name;
        message = ''
          services.zigbee2mqtt.instances.${name}: instance names consist of letters, digits, `-` and `_`.
          Instance names start and end with a letter or digit.
        '';
      }) cfg.instances
      ++ lib.flatten (
        lib.mapAttrsToList (name: instance: [
          {
            assertion = instance.user == defaultAccountName name || config ? users.users.${instance.user};
            message = ''
              services.zigbee2mqtt.instances.${name}.user is set to "${instance.user}".
              Define users.users.${instance.user}, or use the default user "${defaultAccountName name}".
            '';
          }
          {
            assertion = instance.group == defaultAccountName name || config ? users.groups.${instance.group};
            message = ''
              services.zigbee2mqtt.instances.${name}.group is set to "${instance.group}".
              Define users.groups.${instance.group}, or use the default group "${defaultAccountName name}".
            '';
          }
          {
            # User and group names are limited to 31 characters. With a
            # custom user and group this does not apply to the instance
            # name, which is then only used in unit and path names.
            assertion =
              (instance.user != defaultAccountName name && instance.group != defaultAccountName name)
              || builtins.stringLength (defaultAccountName name) <= 31;
            message = ''
              services.zigbee2mqtt.instances.${name}: the default user/group name
              "${defaultAccountName name}" is longer than 31 characters.
              Shorten the instance name to at most 19 characters.
              Or set custom user and group options.
            '';
          }
          {
            assertion =
              let
                dataDir = dataDirStringOf instance;
              in
              dataDir != "/" && dataDir != "/var/lib" && !(lib.elem ".." (lib.splitString "/" dataDir));
            message = ''
              services.zigbee2mqtt.instances.${name}.dataDir "${toString instance.dataDir}" is invalid.
              Set a dedicated data directory.
              Do not set the data directory to "/" or "/var/lib".
              Do not use ".." components in the data directory path.
            '';
          }
        ]) enabledInstances
      )
      ++ [
        {
          assertion = duplicatedDataDirs == [ ];
          message = ''
            services.zigbee2mqtt: multiple instances use the same dataDir (${lib.concatStringsSep ", " duplicatedDataDirs}).
            Give each instance a separate data directory.
          '';
        }
        {
          assertion = duplicatedSerialPorts == [ ];
          message = ''
            services.zigbee2mqtt: multiple instances use the serial port ${lib.concatStringsSep ", " duplicatedSerialPorts}.
            Set a distinct serial port for each instance.
          '';
        }
        {
          assertion = duplicatedBaseTopics == [ ];
          message = ''
            services.zigbee2mqtt: multiple instances use the MQTT base_topic ${lib.concatStringsSep ", " duplicatedBaseTopics}.
            Set a distinct MQTT base_topic for each instance.
          '';
        }
      ];

    systemd.services = lib.mapAttrs' mkService enabledInstances;

    users.users =
      lib.mapAttrs'
        (
          name: instance:
          lib.nameValuePair instance.user (
            {
              home = instance.dataDir;
              createHome = true;
              group = instance.group;
            }
            // lib.optionalAttrs (name == "default") {
              uid = config.ids.uids.zigbee2mqtt;
            }
            // lib.optionalAttrs (name != "default") {
              isSystemUser = true;
            }
          )
        )
        (
          lib.filterAttrs (
            name: instance:
            instance.user == defaultAccountName name && builtins.stringLength instance.user <= 31
          ) enabledInstances
        );

    users.groups =
      lib.mapAttrs'
        (
          name: instance:
          lib.nameValuePair instance.group (
            lib.optionalAttrs (name == "default") {
              gid = config.ids.gids.zigbee2mqtt;
            }
          )
        )
        (
          lib.filterAttrs (
            name: instance:
            instance.group == defaultAccountName name && builtins.stringLength instance.group <= 31
          ) enabledInstances
        );
  };
}
