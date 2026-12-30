{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.matterjs-server;
in
{
  imports = [
    (lib.mkRenamedOptionModule
      [ "services" "matterjs-server" "port" ]
      [ "services" "matterjs-server" "websocketPort" ]
    )
  ];

  options.services.matterjs-server = {
    enable = lib.mkEnableOption "matterjs-server, a Matter Controller WebSocket server based on Matter.js";

    package = lib.mkPackageOption pkgs "matterjs-server" { };

    listenAddress = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "IP address the WebSocket API binds to.";
    };

    websocketPort = lib.mkOption {
      type = lib.types.port;
      default = 5580;
      description = "TCP port the WebSocket API listens on.";
    };

    openFirewall = lib.mkEnableOption null // {
      description = ''
        Whether to open the WebSocket API port in the firewall. If both
        {option}`services.matterjs-server.matterPort` and
        {option}`services.matterjs-server.matterInterfaces` are configured, the
        Matter port (TCP and UDP) is opened on those interfaces as well.
      '';
    };

    matterPort = lib.mkOption {
      type = lib.types.nullOr lib.types.port;
      default = null;
      example = 5540;
      description = "TCP and UDP port for Matter traffic with devices, an ephemeral port is used by default.";
    };

    matterInterfaces = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "enp11s0"
        "wpan0"
      ];
      description = ''
        Network interfaces used for Matter traffic with devices, on which
        {option}`services.matterjs-server.openFirewall` opens
        {option}`services.matterjs-server.matterPort`. This only affects the
        firewall, the server itself listens on all interfaces.

        See [](#module-services-matterjs-server-firewall) for why this is
        needed for battery-powered devices.
      '';
    };

    bluetoothSupport = lib.mkEnableOption ''
      BLE (Bluetooth Low Energy) commissioning support. Select an adapter with
      `--bluetooth-adapter=<id>` in
      {option}`services.matterjs-server.extraArgs`
    '';

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "--primary-interface=enp11s0"
        "--log-level=debug"
      ];
      description = ''
        Additional command-line arguments passed to `matterjs-server`. See
        `matterjs-server --help` for the full list of options.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.websocketPort ];
      interfaces = lib.mkIf (cfg.matterPort != null) (
        lib.genAttrs cfg.matterInterfaces (_: {
          allowedTCPPorts = [ cfg.matterPort ];
          allowedUDPPorts = [ cfg.matterPort ];
        })
      );
    };

    systemd.services.matterjs-server = {
      description = "Matter Controller WebSocket server based on Matter.js";
      documentation = [ "https://github.com/matter-js/matterjs-server" ];

      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];

      path = [ pkgs.iputils ];

      # Read by matter.js itself, the server has no command-line option for it
      environment = lib.mkIf (cfg.matterPort != null) {
        MATTER_NETWORK_PORT = toString cfg.matterPort;
      };

      serviceConfig =
        let
          bluetoothCaps = [
            "CAP_NET_RAW"
            "CAP_NET_ADMIN"
          ];
        in
        {
          ExecStart = lib.escapeShellArgs (
            [
              (lib.getExe cfg.package)
              "--storage-path=%S/matterjs-server"
              "--listen-address=${cfg.listenAddress}"
              "--port=${toString cfg.websocketPort}"
              "--production-mode"
            ]
            ++ cfg.extraArgs
          );

          StateDirectory = "matterjs-server";
          StateDirectoryMode = "0700";

          DynamicUser = true;

          # Required for interaction with hci devices and bluetooth sockets
          AmbientCapabilities = if cfg.bluetoothSupport then bluetoothCaps else [ "" ];
          CapabilityBoundingSet = if cfg.bluetoothSupport then bluetoothCaps else [ "" ];
          LockPersonality = true;
          NoNewPrivileges = true;
          PrivateTmp = true;
          PrivateUsers = !cfg.bluetoothSupport; # Prevents gaining capabilities in the host namespace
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
          RestrictAddressFamilies = [
            "AF_INET"
            "AF_INET6"
            "AF_NETLINK"
            "AF_UNIX"
          ]
          ++ lib.optional cfg.bluetoothSupport "AF_BLUETOOTH";
          RestrictNamespaces = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          SystemCallArchitectures = "native";
          SystemCallFilter = [
            "@system-service"
            "~@privileged"

            # ping from iputils (used for pinging nodes) needs this to drop privileges
            "capset"
            "setuid"
          ];
          UMask = "0077";
        };
    };
  };

  meta = {
    doc = ./matterjs-server.md;
    maintainers = with lib.maintainers; [
      kranzes
      marie
    ];
  };
}
