{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.iperf2;
  keyed = cfg.permitKeyFile != null;

  args =
    lib.cli.toCommandLineGNU { } {
      server = true;
      inherit (cfg) port bind;
      ipv6_domain = cfg.ipv6;
      enhanced = cfg.enhancedReports;
      dual-transport = cfg.dualTransport;
      # Otherwise the listener stops accepting after 20 seconds.
      permit-key-timeout = if keyed then 0 else null;
    }
    ++ cfg.extraFlags;
in
{
  options.services.iperf2 = {
    enable = lib.mkEnableOption "iperf2 network throughput testing server";

    package = lib.mkPackageOption pkgs "iperf2" {
      extraDescription = ''
        Use `pkgs.iperf2.override { enableProfessional = true; }` for
        [](#opt-services.iperf2.permitKeyFile).
      '';
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 5001;
      description = ''
        TCP port to listen on. A port below 1024 grants the service
        `CAP_NET_BIND_SERVICE`.
      '';
    };

    bind = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "192.0.2.1";
      description = ''
        Address to bind to, optionally as `address%interface`.
      '';
    };

    ipv6 = lib.mkOption {
      type = lib.types.bool;
      # iperf2 exits if told to use IPv6 with an IPv4 bind address.
      default = config.networking.enableIPv6 && (cfg.bind == null || lib.hasInfix ":" cfg.bind);
      defaultText = lib.literalExpression ''
        config.networking.enableIPv6
        && (config.services.iperf2.bind == null || lib.hasInfix ":" config.services.iperf2.bind)
      '';
      description = ''
        Listen on IPv6. This includes IPv4 unless
        [](#opt-services.iperf2.bind) is set. Must be off to bind to an IPv4
        address.
      '';
    };

    enhancedReports = lib.mkEnableOption "enhanced reports, such as RTT, CWND and latency";

    dualTransport = lib.mkEnableOption "" // {
      description = ''
        Whether to also listen on UDP, on [](#opt-services.iperf2.port) + 1.
        With a professional-edition [](#opt-services.iperf2.package), this
        listener serves only UDP L4S tests (`--udp-l4s`), not plain UDP.
      '';
    };

    permitKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.externalPath;
      default = null;
      example = "/run/secrets/iperf2-permit-keys.env";
      description = ''
        Path to a file of permit keys that clients must present with
        `--permit-key=<key>`. It uses `EnvironmentFile=` syntax; every line
        whose name contains `PERMIT_KEY`, such as `PERMIT_KEY=hunter2`,
        adds one valid key.

        The file is passed in with systemd `LoadCredential=`, so it can be
        readable by root only. Run `systemctl reload iperf2` after changing
        it; running tests are not interrupted.

        Needs a professional-edition [](#opt-services.iperf2.package).
      '';
    };

    openFirewall = lib.mkEnableOption "opening the firewall for the TCP port, and the UDP port of [](#opt-services.iperf2.dualTransport)";

    extraFlags = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "--interval"
        "10"
      ];
      description = "Extra flags to pass to {manpage}`iperf(1)`.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = keyed -> cfg.package.professional or false;
        message = ''
          services.iperf2.permitKeyFile needs the iperf2 professional edition. Set
          services.iperf2.package = pkgs.iperf2.override { enableProfessional = true; };
        '';
      }
      {
        assertion = cfg.dualTransport -> cfg.port < 65535;
        message = "services.iperf2.dualTransport also listens on port + 1, so port must be below 65535.";
      }
    ];

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.port ];
      allowedUDPPorts = lib.optional cfg.dualTransport (cfg.port + 1);
    };

    systemd.services.iperf2 = {
      description = "iperf2 network throughput testing server";
      documentation = [
        "man:iperf(1)"
        "https://iperf2.sourceforge.io/iperf-manpage.html"
      ];
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        ExecStart =
          utils.escapeSystemdExecArgs ([ (lib.getExe cfg.package) ] ++ args)
          # %d is the credentials directory, so this part must stay unescaped.
          + lib.optionalString keyed " --permit-key-file=%d/permit-keys";
        # Reload re-reads the credential, then tells iperf2 to load the keys.
        RefreshOnReload = "credentials";
        ExecReload = "${lib.getExe' pkgs.coreutils "kill"} -HUP $MAINPID";
        Type = "exec";
        # An unattended responder should come back however it exited.
        Restart = "always";
        RestartSec = 5;
        LoadCredential = lib.optional keyed "permit-keys:${cfg.permitKeyFile}";
        # Every client connection holds a socket.
        LimitNOFILE = 65536;

        # No CPUQuota or MemoryMax: limits would skew the measurements.
        # DynamicUser implies NoNewPrivileges, PrivateTmp, RestrictSUIDSGID
        # and ProtectSystem=strict.
        DynamicUser = true;
        # Only needed to bind ports below 1024.
        AmbientCapabilities = lib.optional (cfg.port < 1024) "CAP_NET_BIND_SERVICE";
        CapabilityBoundingSet = if cfg.port < 1024 then "CAP_NET_BIND_SERVICE" else "";
        PrivateDevices = true;
        ProtectHome = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          # Interface lookups, e.g. for `--bind address%interface`.
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
        UMask = "0077";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ randomizedcoder ];
}
