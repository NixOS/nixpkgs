{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    attrNames
    genAttrs
    getExe
    intersectLists
    mapAttrs'
    mapAttrsToList
    mkEnableOption
    mkIf
    mkMerge
    mkOption
    mkPackageOption
    types
    ;

  # local-cert is most likely not a secret, but it wouldn't hurt
  # client-cert may be a certificate+private key bundle, so it definitely needs to be in this list
  credentialPathFields = [
    "local-cert"
    "local-priv"
    "client-cert"
    "client-priv"
  ];
  credentialIdentifier = field: "auto-${field}";

  format = import ./format.nix { inherit lib pkgs; };

  instanceSettingsModule = types.submodule {
    freeformType = format.type;
    options = {
      host = mkOption {
        type = types.str;
        description = ''
          Connect to host.
        '';
      };
      local-port = mkOption {
        type = types.port;
        default = 6697;
        description = ''
          Bind to port.
        '';
        example = 6767;
      };
    };
  };

  instanceModule = types.submodule {
    options = {
      openFirewall = mkOption {
        default = false;
        description = ''
          Whether to open this instance's listen port on the firewall.
        '';
        example = true;
        type = types.bool;
      };

      environmentFiles = mkOption {
        default = [ ];
        description = ''
          Environment files loaded by the systemd service of this instance.
        '';
        example = true;
        type = types.listOf types.path;
      };

      settings = mkOption {
        default = { };
        description = ''
          Configuration for the pounce instance.

          See {manpage}`pounce(1)` for available options.
        '';
        type = instanceSettingsModule;
      };
    };
  };
  cfg = config.services.pounce;
in
{
  options.services.pounce = {
    enable = mkEnableOption "pounce an IRC bouncer";

    package = mkPackageOption pkgs "pounce" { };

    instances = mkOption {
      type = types.attrsOf instanceModule;
      default = { };
      description = ''
        Attribute set of pounce instances.
      '';
      example = {
        libera = {
          settings = {
            host = "irc.libera.chat";
            port = 6697;
            nick = "pouncer";
          };
        };
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.instances != { };
        message = "pounce: Instances must be configured in services.pounce.instances";
      }
    ]
    ++ mapAttrsToList (name: cfg': {
      assertion = cfg'.settings ? host;
      message = "pounce: services.pounce.instances.\"${name}\".settings.host is required but not set.";
    }) cfg.instances;

    networking.firewall.allowedTCPPorts = mkMerge (
      mapAttrsToList (_: cfg': mkIf cfg'.openFirewall [ cfg'.settings.local-port ]) cfg.instances
    );

    systemd.services = mapAttrs' (
      name: cfg':
      let
        inherit (cfg') settings;

        # Handle file paths that tend to be outside of the Nix store
        credentials = intersectLists (attrNames settings) credentialPathFields;
        remapped =
          settings // genAttrs credentials (field: "$CREDENTIALS_DIRECTORY/${credentialIdentifier field}");

        configFile = format.generate "pounce-${name}.conf" remapped;
      in
      lib.nameValuePair "pounce-${name}" {
        after = [ "network.target" ];
        description = "Pounce, IRC bouncer; ${name}";
        serviceConfig = {
          DynamicUser = true;
          Environment = [ "HOME=/var/lib/pounce/${name}" ];
          EnvironmentFile = mkIf (cfg'.environmentFiles != [ ]) cfg'.environmentFiles;
          ExecStart = [ "${getExe cfg.package} \${STATE_DIRECTORY}/config" ];
          ExecStartPre = [ "${getExe pkgs.envsubst} -i ${configFile} -o \${STATE_DIRECTORY}/config" ];
          LoadCredential = map (field: "${credentialIdentifier field}:${settings.${field}}") credentials;
          Restart = "on-failure";
          StateDirectory = "pounce/${name}";
        };
        wantedBy = [ "multi-user.target" ];
      }
    ) cfg.instances;
  };

  meta = {
    doc = ./pounce.md;
    maintainers = with lib.maintainers; [ Scrumplex ];
  };
}
