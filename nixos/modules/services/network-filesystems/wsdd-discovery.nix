{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.wsdd-discovery;
  sourcePort = 37020; # Same as in upstream's wsdd-discovery.service
in
{
  options.services.wsdd-discovery = {
    enable = lib.mkEnableOption "" // {
      description = ''
        Whether to enable discovery of Windows machines and other WS-Discovery hosts with wsdd.
        wsdd serves the hosts it finds on {file}`/run/wsdd.socket`.
      '';
    };

    package = lib.mkPackageOption pkgs "wsdd" { };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to open the firewall for UDP ports 3702 and ${toString sourcePort}.
        wsdd receives host announcements on the first and the replies to its probes on the second.
        Unless these ports are open, wsdd finds no hosts.
      '';
    };

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "--shortlog" ];
      example = [
        "--shortlog"
        "--interface"
        "eth0"
      ];
      description = ''
        Additional arguments for wsdd.

        Do not pass `--listen` or `--source-port`, since they would replace the socket and the firewall port that this module sets up.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.sockets.wsdd-discovery = {
      description = "Web Services Dynamic Discovery API socket";
      documentation = [ "man:wsdd(8)" ];
      wantedBy = [ "sockets.target" ];
      listenStreams = [ "/run/wsdd.socket" ];
    };

    systemd.services.wsdd-discovery = {
      description = "Web Services Dynamic Discovery service";
      documentation = [ "man:wsdd(8)" ];
      requires = [ "wsdd-discovery.socket" ];
      serviceConfig = {
        ExecStart = utils.escapeSystemdExecArgs (
          [
            (lib.getExe cfg.package)
            "--source-port=${toString sourcePort}"
            "--no-host"
            "--discovery"
          ]
          ++ cfg.extraArgs
        );
        DynamicUser = true;
        CapabilityBoundingSet = "";
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        ProtectHostname = true;
        ProtectClock = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
        ];
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        PrivateMounts = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = "~@cpu-emulation @debug @mount @obsolete @privileged @resources";
      };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedUDPPorts = [
        3702
        sourcePort
      ];
    };
  };

  meta.maintainers = with lib.maintainers; [ ilkecan ];
}
