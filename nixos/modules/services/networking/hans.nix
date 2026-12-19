{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.hans;

  extraArgsOption = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = ''
      Additional command-line arguments for Hans, added after those set by the
      module.
    '';
    example = [ "-v" ];
  };

  extraConfigOption = lib.mkOption {
    type = lib.types.str;
    default = "";
    description = ''
      Additional command-line arguments for Hans as a single string.
      Deprecated, use `extraArgs` instead.
    '';
    example = "-v";
  };

  passwordFileOption = lib.mkOption {
    type = lib.types.str;
    example = "/run/secrets/hans";
    description = "File that contains the passphrase shared by client and server.";
  };

  # Hans runs as a dynamic user with only the two capabilities it needs: the
  # raw ICMP socket, and creating and configuring the TUN device.
  serviceConfig = passwordFile: args: extraArgs: extraConfig: {
    ExecStart = lib.concatStringsSep " " [
      (utils.escapeSystemdExecArg (lib.getExe cfg.package))
      "--passphrase-file %d/passphrase"
      (utils.escapeSystemdExecArgs (args ++ extraArgs))
      extraConfig
    ];
    LoadCredential = "passphrase:${passwordFile}";
    Restart = "always";
    RestartSec = "30s";

    DynamicUser = true;
    User = "hans-service";
    AmbientCapabilities = [
      "CAP_NET_RAW"
      "CAP_NET_ADMIN"
    ];
    CapabilityBoundingSet = [
      "CAP_NET_RAW"
      "CAP_NET_ADMIN"
    ];

    DeviceAllow = "/dev/net/tun rw";
    DevicePolicy = "closed";
    LockPersonality = true;
    MemoryDenyWriteExecute = true;
    ProcSubset = "pid";
    ProtectClock = true;
    ProtectControlGroups = true;
    ProtectHome = true;
    ProtectHostname = true;
    ProtectKernelLogs = true;
    ProtectKernelModules = true;
    ProtectKernelTunables = true;
    ProtectProc = "invisible";
    # AF_INET6, AF_NETLINK and AF_UNIX for name resolution: IPv6 name
    # servers, glibc's address checks, and nscd or systemd-resolved.
    RestrictAddressFamilies = [
      "AF_INET"
      "AF_INET6"
      "AF_NETLINK"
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

  deprecatedExtraConfig = path: "${path}.extraConfig is deprecated, use ${path}.extraArgs instead.";
in
{
  imports = [
    (lib.mkRenamedOptionModule
      [ "services" "hans" "server" "ip" ]
      [ "services" "hans" "server" "network" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "hans" "server" "respondToSystemPings" ]
      [ "services" "hans" "server" "respondToPings" ]
    )
  ];

  options = {
    services.hans = {
      package = lib.mkPackageOption pkgs "hans" { };

      clients = lib.mkOption {
        default = { };
        description = ''
          Hans clients. Each attribute defines a systemd service `hans-<name>`
          that runs one client.
        '';
        example = lib.literalExpression ''
          {
            home = {
              server = "192.0.2.1";
              passwordFile = "/run/secrets/hans";
              extraArgs = [ "-v" ];
            };
          }
        '';
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              server = lib.mkOption {
                type = lib.types.str;
                description = "Host name or IP address of the server running Hans.";
                example = "192.0.2.1";
              };

              extraArgs = extraArgsOption;
              extraConfig = extraConfigOption;
              passwordFile = passwordFileOption;
            };
          }
        );
      };

      server = {
        enable = lib.mkEnableOption "the Hans server";

        network = lib.mkOption {
          type = lib.types.str;
          description = ''
            Network prefix of the tunnel subnet, ending in .0.
            The server uses .1 and assigns clients addresses starting at .100.
          '';
          example = "198.51.100.0";
        };

        respondToPings = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Whether Hans answers ordinary pings in place of the kernel. The
            kernel's echo replies are turned off.
          '';
        };

        extraArgs = extraArgsOption;
        extraConfig = extraConfigOption;
        passwordFile = passwordFileOption;
      };
    };
  };

  config = lib.mkIf (cfg.server.enable || cfg.clients != { }) {
    assertions = [
      {
        assertion = !cfg.server.enable || lib.hasSuffix ".0" cfg.server.network;
        message = "services.hans.server.network must end in .0, like 198.51.100.0.";
      }
    ];

    warnings =
      lib.optional (cfg.server.extraConfig != "") (deprecatedExtraConfig "services.hans.server")
      ++ lib.mapAttrsToList (name: _: deprecatedExtraConfig "services.hans.clients.${name}") (
        lib.filterAttrs (_: client: client.extraConfig != "") cfg.clients
      );

    boot.kernel.sysctl = lib.optionalAttrs cfg.server.respondToPings {
      "net.ipv4.icmp_echo_ignore_all" = 1;
    };

    boot.kernelModules = [ "tun" ];

    systemd.services =
      lib.mapAttrs' (
        name: client:
        lib.nameValuePair "hans-${name}" {
          description = "Hans client - ${name}";
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = serviceConfig client.passwordFile [
            "-c"
            client.server
          ] client.extraArgs client.extraConfig;
        }
      ) cfg.clients
      // {
        hans = lib.mkIf cfg.server.enable {
          description = "Hans server";
          after = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = serviceConfig cfg.server.passwordFile (
            [
              "-s"
              cfg.server.network
            ]
            ++ lib.optional cfg.server.respondToPings "-r"
          ) cfg.server.extraArgs cfg.server.extraConfig;
        };
      };
  };

  meta.maintainers = with lib.maintainers; [
    friedrich
    paumr
  ];
}
