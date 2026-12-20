{
  config,
  lib,
  pkgs,
  ...
}:
let

  cfg = config.services.nebula;
  enabledNetworks = lib.filterAttrs (n: v: v.enable) cfg.networks;

  genSettings =
    netName: netCfg:
    lib.recursiveUpdate {
      pki = {
        ca = netCfg.ca;
        cert = netCfg.cert;
        key = netCfg.key;
      };
      static_host_map = netCfg.staticHostMap;
      lighthouse = {
        am_lighthouse = netCfg.isLighthouse;
        hosts = netCfg.lighthouses;
        serve_dns = netCfg.lighthouse.dns.enable;
        dns.host = netCfg.lighthouse.dns.host;
        dns.port = netCfg.lighthouse.dns.port;
      };
      relay = {
        am_relay = netCfg.isRelay;
        relays = netCfg.relays;
        use_relays = true;
      };
      listen = {
        host = netCfg.listen.host;
        port = resolveFinalPort netCfg;
      }
      // lib.optionalAttrs (netCfg.listen.udpOffloads != null) {
        udp_offloads = netCfg.listen.udpOffloads;
      };
      tun = {
        disabled = netCfg.tun.disable;
        dev = netCfg.tun.device;
      }
      // lib.optionalAttrs (netCfg.tun.useOffloads != null) {
        use_offloads = netCfg.tun.useOffloads;
      };
      firewall = {
        inbound = netCfg.firewall.inbound;
        outbound = netCfg.firewall.outbound;
      };
      local_api = {
        control.socket = "/var/run/nebula/${netName}/ctl.sock";
        info.socket = "/var/run/nebula/${netName}/info.sock";
      };
    } netCfg.settings;
  format = pkgs.formats.yaml { };

  genConfigFile =
    netName: settings:
    format.generate "nebula-config-${netName}.yml" (
      lib.warnIf
        ((settings.lighthouse.am_lighthouse || settings.relay.am_relay) && settings.listen.port == 0)
        ''
          Nebula network '${netName}' is configured as a lighthouse or relay, and its port is ${toString settings.listen.port}.
          You will likely experience connectivity issues: https://nebula.defined.net/docs/config/listen/#listenport
        ''
        settings
    );

  nameToId = netName: "nebula-${netName}";

  resolveFinalPort =
    netCfg:
    if netCfg.listen.port == null then
      if (netCfg.isLighthouse || netCfg.isRelay) then 4242 else 0
    else
      netCfg.listen.port;

  # Default for tun.use_offloads and listen.udp_offloads. null means unset.
  defaultOffload = netCfg: if lib.versionAtLeast netCfg.package.version "1.12.0" then true else null;
in
{
  # Interface

  options = {
    services.nebula = {
      networks = lib.mkOption {
        description = "Nebula network definitions.";
        default = { };
        type = lib.types.attrsOf (
          lib.types.submodule (
            { name, ... }: {
              options = {
                enable = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "Enable or disable this network.";
                };

                package = lib.mkPackageOption pkgs "nebula" { };

                ca = lib.mkOption {
                  type = lib.types.path;
                  description = "Path to the certificate authority certificate.";
                  example = "/etc/nebula/ca.crt";
                };

                cert = lib.mkOption {
                  type = lib.types.path;
                  description = "Path to the host certificate.";
                  example = "/etc/nebula/host.crt";
                };

                key = lib.mkOption {
                  type = lib.types.oneOf [
                    lib.types.nonEmptyStr
                    lib.types.path
                  ];
                  description = "Path or reference to the host key.";
                  example = "/etc/nebula/host.key";
                };

                enableReload = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = ''
                    Enable automatic config reload on config change.
                    This setting is not enabled by default as nix cannot determine if the config change is reloadable.
                    Please refer to the [config reference](https://nebula.defined.net/docs/config/) for documentation on reloadable changes.
                  '';
                };

                staticHostMap = lib.mkOption {
                  type = lib.types.attrsOf (lib.types.listOf (lib.types.str));
                  default = { };
                  description = ''
                    The static host map defines a set of hosts with fixed IP addresses on the internet (or any network).
                    A host can have multiple fixed IP addresses defined here, and nebula will try each when establishing a tunnel.
                  '';
                  example = {
                    "192.168.100.1" = [ "100.64.22.11:4242" ];
                  };
                };

                isLighthouse = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether this node is a lighthouse.";
                };

                isRelay = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether this node is a relay.";
                };

                lighthouse.dns.enable = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether this lighthouse node should serve DNS.";
                };

                lighthouse.dns.host = lib.mkOption {
                  type = lib.types.str;
                  default = "localhost";
                  description = ''
                    IP address on which nebula lighthouse should serve DNS.
                    'localhost' is a good default to ensure the service does not listen on public interfaces;
                    use a Nebula address like 10.0.0.5 to make DNS resolution available to nebula hosts only.
                  '';
                };

                lighthouse.dns.port = lib.mkOption {
                  type = lib.types.nullOr lib.types.port;
                  default = 5353;
                  description = "UDP port number for lighthouse DNS server.";
                };

                lighthouses = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                  description = ''
                    List of IPs of lighthouse hosts this node should report to and query from. This should be empty on lighthouse
                    nodes. The IPs should be the lighthouse's Nebula IPs, not their external IPs.
                  '';
                  example = [ "192.168.100.1" ];
                };

                relays = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                  description = ''
                    List of IPs of relays that this node should allow traffic from.
                  '';
                  example = [ "192.168.100.1" ];
                };

                listen.host = lib.mkOption {
                  type = lib.types.str;
                  default = "0.0.0.0";
                  description = "IP address to listen on.";
                };

                listen.port = lib.mkOption {
                  type = lib.types.nullOr lib.types.port;
                  default = null;
                  defaultText = lib.literalExpression ''
                    if (config.services.nebula.networks.''${name}.isLighthouse ||
                        config.services.nebula.networks.''${name}.isRelay) then
                      4242
                    else
                      0;
                  '';
                  description = "Port number to listen on.";
                };

                listen.udpOffloads = lib.mkOption {
                  type = lib.types.nullOr lib.types.bool;
                  default = defaultOffload cfg.networks.${name};
                  defaultText = lib.literalExpression ''if lib.versionAtLeast cfg.networks.''${name}.package.version "1.12.0" then true else null'';
                  description = ''
                    Enables UDP Generic Segmentation Offload (GSO, Linux kernel 4.18+)
                    and Generic Receive Offload (GRO) on the UDP socket(s).
                    Supported from Nebula 1.12, where it defaults to true. null means unset.
                    See: https://nebula.defined.net/docs/config/listen/#listenudp_offloads
                  '';
                };

                tun.disable = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = ''
                    When tun is disabled, a lighthouse can be started without a local tun interface (and therefore without root).
                  '';
                };

                tun.device = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = "nebula.${name}";
                  description = "Name of the tun device. Defaults to nebula.\${networkName}.";
                };

                tun.useOffloads = lib.mkOption {
                  type = lib.types.nullOr lib.types.bool;
                  default = defaultOffload cfg.networks.${name};
                  defaultText = lib.literalExpression ''if lib.versionAtLeast cfg.networks.''${name}.package.version "1.12.0" then true else null'';
                  description = ''
                    Enable segment offloading on the tun device.
                    Supported from Nebula 1.12, where it defaults to true. null means unset.
                    See: https://nebula.defined.net/docs/config/tun/#tunuse_offloads
                  '';
                };

                firewall.outbound = lib.mkOption {
                  type = lib.types.listOf lib.types.attrs;
                  default = [ ];
                  description = "Firewall rules for outbound traffic.";
                  example = [
                    {
                      port = "any";
                      proto = "any";
                      host = "any";
                    }
                  ];
                };

                firewall.inbound = lib.mkOption {
                  type = lib.types.listOf lib.types.attrs;
                  default = [ ];
                  description = "Firewall rules for inbound traffic.";
                  example = [
                    {
                      port = "any";
                      proto = "any";
                      host = "any";
                    }
                  ];
                };

                settings = lib.mkOption {
                  type = format.type;
                  default = { };
                  description = ''
                    Nebula configuration. Refer to
                    <https://github.com/slackhq/nebula/blob/master/examples/config.yml>
                    for details on supported values.
                  '';
                  example = lib.literalExpression ''
                    {
                      lighthouse.interval = 15;
                    }
                  '';
                };

                user = lib.mkOption {
                  type = lib.types.str;
                  default = nameToId name;
                  description = ''
                    User under which the nebula daemon is run for this network.

                    ::: {.note}
                    A user will be created if this config is left to the default value.
                    :::
                  '';
                };

                group = lib.mkOption {
                  type = lib.types.str;
                  default = nameToId name;
                  description = ''
                    Group under which the nebula daemon is run for this network.

                    ::: {.note}
                    The group will be created if this config is left to the default value.
                    :::
                  '';
                };
              };
            }
          )
        );
      };
    };
  };

  # Implementation
  config = lib.mkIf (enabledNetworks != { }) {
    assertions = lib.mapAttrsToList (netName: netCfg: {
      # IFNAMSIZ caps network device names to 16 chars (including NULL terminator).
      # Without this check, users might end up with a truncated interface name.
      assertion = netCfg.tun.disable || builtins.stringLength netCfg.tun.device <= 15;
      message = ''
        Network device names can't be longer than 15 chars.
        `config.services.nebula.networks.${netName}.tun.device` is set to "${netCfg.tun.device}" which is above the limit.
        Please assign `tun.device` to something shorter.
      '';
    }) enabledNetworks;

    systemd.services = lib.mkMerge (
      lib.mapAttrsToList (
        netName: netCfg:
        let
          settings = genSettings netName netCfg;
          generatedConfigFile = genConfigFile netName settings;
          configFile =
            if ((lib.versionAtLeast config.system.stateVersion "25.11") || netCfg.enableReload) then
              "/etc/nebula/${netName}.yml"
            else
              generatedConfigFile;
          capabilities =
            let
              nebulaPort = if !settings.tun.disabled then settings.listen.port else 0;
              dnsPort = if settings.lighthouse.serve_dns then settings.lighthouse.dns.port else 0;
            in
            lib.concatStringsSep " " (
              # creation of tunnel interfaces
              lib.optional (!settings.tun.disabled) "CAP_NET_ADMIN"
              # binding to privileged ports
              ++ lib.optional (
                nebulaPort > 0 && nebulaPort < 1024 || dnsPort > 0 && dnsPort < 1024
              ) "CAP_NET_BIND_SERVICE"
            );
        in
        {
          # Create the systemd service for Nebula.
          "nebula@${netName}" = {
            description = "Nebula VPN service for ${netName}";
            wants = [ "basic.target" ];
            after = [
              "basic.target"
              "network.target"
            ];
            before = [ "sshd.service" ];
            wantedBy = [ "multi-user.target" ];
            restartTriggers = lib.optional (!netCfg.enableReload) generatedConfigFile;
            reloadTriggers = lib.optional netCfg.enableReload generatedConfigFile;
            serviceConfig = {
              Type = "notify";
              Restart = "always";
              ExecStart = "${netCfg.package}/bin/nebula -config ${configFile}";
              ExecReload = "${pkgs.coreutils}/bin/kill -s HUP $MAINPID";
              UMask = "0027";
              CapabilityBoundingSet = capabilities;
              AmbientCapabilities = capabilities;
              LockPersonality = true;
              NoNewPrivileges = true;
              PrivateDevices = false; # needs access to /dev/net/tun (below)
              DeviceAllow = "/dev/net/tun rw";
              DevicePolicy = "closed";
              PrivateTmp = true;
              PrivateUsers = false; # CapabilityBoundingSet needs to apply to the host namespace
              ProtectClock = true;
              ProtectControlGroups = true;
              ProtectHome = true;
              ProtectHostname = true;
              ProtectKernelLogs = true;
              ProtectKernelModules = true;
              ProtectKernelTunables = true;
              ProtectProc = "invisible";
              ProtectSystem = true;
              RestrictNamespaces = true;
              RestrictSUIDSGID = true;
              RuntimeDirectory = "nebula/${netName}";
              User = netCfg.user;
              Group = netCfg.group;
            };
            unitConfig.StartLimitIntervalSec = 0; # ensure Restart=always is always honoured (networks can go down for arbitrarily long)
          };
        }
      ) enabledNetworks
    );

    environment.etc = lib.mkMerge (
      lib.mapAttrsToList
        (netName: netCfg: {
          "nebula/${netName}.yml" = {
            source = genConfigFile netName (genSettings netName netCfg);
            mode = "0440";
            user = netCfg.user;
          };
        })
        (
          lib.filterAttrs (
            _: netCfg: netCfg.enableReload || (lib.versionAtLeast config.system.stateVersion "25.11")
          ) enabledNetworks
        )
    );

    # Open the chosen ports for UDP.
    networking.firewall.allowedUDPPorts = lib.unique (
      lib.filter (port: port > 0) (
        lib.mapAttrsToList (netName: netCfg: resolveFinalPort netCfg) enabledNetworks
      )
    );

    # Create the service users and groups.
    users.users = lib.mkMerge (
      lib.mapAttrsToList (
        netName: netCfg:
        lib.optionalAttrs (netCfg.user == nameToId netName) {
          ${nameToId netName} = {
            group = netCfg.group;
            description = "Nebula service user for network ${netName}";
            isSystemUser = true;
          };
        }
      ) enabledNetworks
    );

    users.groups = lib.mkMerge (
      lib.mapAttrsToList (
        netName: netCfg:
        lib.optionalAttrs (netCfg.group == nameToId netName) {
          ${nameToId netName} = { };
        }
      ) enabledNetworks
    );
  };

  meta.maintainers = with lib.maintainers; [
    numinit
    siriobalmelli
  ];
}
