{
  config,
  lib,
  pkgs,
  utils,
  ...
}:

let
  inherit (lib)
    escapeShellArg
    getExe
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    optionalAttrs
    optionalString
    optionals
    types
    ;

  cfg = config.services.camilladsp;

  settingsFormat = pkgs.formats.yaml { };

  configPath =
    if cfg.mutableConfig != null then
      cfg.mutableConfig.path
    else if cfg.configFile != null then
      cfg.configFile
    else if cfg.settings != { } then
      settingsFormat.generate "camilladsp.yml" cfg.settings
    else
      null;

  waitForSystemdDeviceUnits = map (
    path: "${utils.escapeSystemdPath path}.device"
  ) cfg.waitForSystemdPaths;
in
{
  options.services.camilladsp = {
    enable = mkEnableOption "CamillaDSP audio processing daemon";

    package = mkPackageOption pkgs "camilladsp" { };

    settings = mkOption {
      type = settingsFormat.type;
      default = { };
      description = ''
        Immutable configuration rendered into the Nix store. Mutually
        exclusive with {option}`configFile` and {option}`mutableConfig`.
      '';
    };

    configFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        Immutable configuration file, read as-is. Mutually exclusive with
        {option}`settings` and {option}`mutableConfig`.

        Use {option}`mutableConfig` instead when a tool updates the file at
        runtime.
      '';
    };

    mutableConfig = mkOption {
      type = types.nullOr (
        types.submodule {
          options = {
            path = mkOption {
              type = types.path;
              default = "/var/lib/camilladsp/config.yml";
              description = ''
                Writable configuration path. CamillaGUI and similar tools
                rewrite this file.
              '';
            };

            initial = mkOption {
              type = types.nullOr settingsFormat.type;
              default = null;
              description = "Configuration copied to `path` on first start when the file is missing.";
            };
          };
        }
      );
      default = null;
      description = ''
        Runtime-managed configuration at a writable path. `initial` seeds the
        file once; tools such as CamillaGUI can save changes afterwards.

        Mutually exclusive with {option}`settings` and {option}`configFile`.
      '';
    };

    statePath = mkOption {
      type = types.nullOr types.path;
      default = "/var/lib/camilladsp/state.yml";
      description = "Path to CamillaDSP's state file. Set to `null` to disable it.";
    };

    address = mkOption {
      type = types.nullOr types.str;
      default = "127.0.0.1";
      example = "0.0.0.0";
      description = "Address on which the CamillaDSP websocket server listens. Set to `null` to disable it.";
    };

    port = mkOption {
      type = types.nullOr types.port;
      default = 5005;
      description = "Port on which the CamillaDSP websocket server listens. Set to `null` to disable it.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Open {option}`port` in the firewall. Only relevant when
        {option}`address` is not `127.0.0.1` or `::1`.
      '';
    };

    wait = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Start CamillaDSP with `--wait` to upload a configuration over the
        websocket interface instead of loading a file.
      '';
    };

    waitForSystemdPaths = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "/dev/snd/by-id/usb-Generic_USB_Audio_Device_000000000000-00"
        "/sys/bus/pci/devices/0000:00:1f.3"
      ];
      description = ''
        Device or sysfs paths converted to systemd `.device` units. The
        CamillaDSP service waits for these units before starting, so a device
        that is not ready yet delays startup instead of making CamillaDSP exit
        with an error.
      '';
    };

    logLevel = mkOption {
      type = types.enum [
        "trace"
        "debug"
        "info"
        "warn"
        "error"
        "off"
      ];
      default = "info";
      description = "CamillaDSP log level.";
    };

    user = mkOption {
      type = types.str;
      default = "camilladsp";
      description = "User account under which CamillaDSP runs.";
    };

    group = mkOption {
      type = types.str;
      default = "camilladsp";
      description = "Group under which CamillaDSP runs.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = !(cfg.configFile != null && cfg.settings != { });
        message = ''
          services.camilladsp.configFile and services.camilladsp.settings are
          mutually exclusive. Use one immutable configuration source.
        '';
      }
      {
        assertion = cfg.mutableConfig == null || (cfg.configFile == null && cfg.settings == { });
        message = ''
          services.camilladsp.mutableConfig is mutually exclusive with
          services.camilladsp.settings and services.camilladsp.configFile.
        '';
      }
      {
        assertion = configPath != null || (cfg.wait && cfg.port != null);
        message = ''
          services.camilladsp requires settings, configFile, or mutableConfig,
          or wait enabled together with port.
        '';
      }
      {
        assertion = !(cfg.wait && configPath != null);
        message = ''
          services.camilladsp.wait requires services.camilladsp.settings to be
          empty, services.camilladsp.configFile to be `null`, and
          services.camilladsp.mutableConfig to be `null`, because CamillaDSP
          does not accept a config file when waiting for one over the
          websocket.
        '';
      }
    ];

    users.groups = optionalAttrs (cfg.group == "camilladsp") {
      camilladsp = { };
    };
    users.users = optionalAttrs (cfg.user == "camilladsp") {
      camilladsp = {
        isSystemUser = true;
        group = cfg.group;
        extraGroups = [ "audio" ];
      };
    };

    networking.firewall.allowedTCPPorts = optionals (cfg.openFirewall && cfg.port != null) [
      cfg.port
    ];

    systemd.services.camilladsp = {
      description = "CamillaDSP audio processing daemon";
      documentation = [
        "https://github.com/HEnquist/camilladsp"
        "https://github.com/HEnquist/camilladsp/blob/master/README.md#how-to-run"
      ];
      wantedBy = [ "multi-user.target" ];
      wants = waitForSystemdDeviceUnits;
      after = [ "sound.target" ] ++ waitForSystemdDeviceUnits;

      preStart = optionalString (cfg.mutableConfig != null && cfg.mutableConfig.initial != null) ''
        if [[ ! -e ${escapeShellArg (toString cfg.mutableConfig.path)} ]]; then
          ${pkgs.coreutils}/bin/install -Dm644 ${settingsFormat.generate "camilladsp-initial.yml" cfg.mutableConfig.initial} ${escapeShellArg (toString cfg.mutableConfig.path)}
        fi
      '';

      serviceConfig = {
        ExecStart = utils.escapeSystemdExecArgs (
          [
            (getExe cfg.package)
            "--loglevel"
            cfg.logLevel
          ]
          ++ optionals (cfg.statePath != null) [
            "--statefile"
            (toString cfg.statePath)
          ]
          ++ optionals (cfg.address != null) [
            "--address"
            cfg.address
          ]
          ++ optionals (cfg.port != null) [
            "--port"
            (toString cfg.port)
          ]
          ++ optionals cfg.wait [ "--wait" ]
          ++ optionals (configPath != null) [ (toString configPath) ]
        );
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";

        Restart = "on-failure";
        RestartSec = 3;

        StateDirectory = "camilladsp";
        User = cfg.user;
        Group = cfg.group;
        SupplementaryGroups = [ "audio" ];

        PrivateTmp = true;
      };
    };
  };

  meta = {
    maintainers = with lib.maintainers; [ brainrape ];
  };
}
