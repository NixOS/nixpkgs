{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.nordvpn;
  defaultUser = "nordvpn";
  defaultGroup = "nordvpn";

  nordvpn =
    let
      cli = cfg.package.cli.overrideAttrs (old: {
        preBuild =
          let
            extraPreBuild = lib.optionalString (cfg.group != defaultGroup) ''
              substituteInPlace internal/permissions.go \
                --replace-fail \
                      'string{"nordvpn"}' \
                      'string{"${cfg.group}"}'

              substituteInPlace internal/constants.go \
                  --replace-fail \
                      'NordvpnGroup = "nordvpn"' \
                      'NordvpnGroup = "${cfg.group}"'
            '';
          in
          extraPreBuild + (old.preBuild or "");

        # postFixup wraps nordvpnd so that it can find binaries that it calls.
        # here, instead, use systemd to update the path to those binaries.
        postFixup = "";
      });
    in
    pkgs.symlinkJoin {
      inherit (cfg.package) pname version meta;
      paths = [
        cli
        cfg.package.gui
      ];
    };
in
{
  options.services.nordvpn = {
    enable = lib.mkEnableOption "Enable NordVPN";
    package = lib.mkPackageOption pkgs "nordvpn" { };
    user = lib.mkOption {
      type = lib.types.str;
      default = defaultUser;
      description = ''
        The User that owns the `nordvpnd` systemd process.
        If overriding the default, a user with the same name must exist.
      '';
    };
    group = lib.mkOption {
      type = lib.types.str;
      default = defaultGroup;
      description = ''
        The Group that owns the `nordvpnd` systemd process.
        If overriding the default, a group with the same name must exist.
      '';
    };
  };

  config = lib.mkIf cfg.enable {

    # create the default user if that's the one used
    users.users = lib.mkIf (cfg.user == defaultUser) {
      ${defaultUser} = {
        description = "User that runs `nordvpnd`.";
        group = cfg.group;
        isSystemUser = true;
      };
    };

    # create the default group if that's the one used
    users.groups = lib.mkIf (cfg.group == defaultGroup) {
      ${defaultGroup} = { };
    };

    # nordvpnd uses resolved to configure dns
    services.resolved.enable = true;

    networking.firewall = {
      # encrypted tunnels with the server and with other meshnet peers
      # can trust those
      trustedInterfaces = [ "nordlynx" ];
    };

    # policy that allows nordvpnd to configure dns
    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          var actions = [
            "org.freedesktop.resolve1.revert",
            "org.freedesktop.resolve1.set-default-route",
            "org.freedesktop.resolve1.set-dns-servers",
            "org.freedesktop.resolve1.set-dnssec",
            "org.freedesktop.resolve1.set-domains",
          ];
          if (actions.indexOf(action.id) >= 0
              && subject.isInGroup("${cfg.group}")) {
            return polkit.Result.YES;
          }
        });
      '';
    };

    environment.systemPackages = [
      nordvpn
    ];

    boot.kernelModules = [
      "tun" # needed by openvpn
      "wireguard" # needed by nordlynx
    ];

    systemd.services.nordvpnd = {
      after = [
        "network-online.target"
        "nordvpnd.socket"
      ];
      requires = [ "nordvpnd.socket" ];
      description = "NordVPN daemon.";
      path = (
        with pkgs;
        [
          e2fsprogs
          iproute2
          libxslt
          nftables
          procps
          wireguard-tools
        ]
        ++ [ nordvpn ]
      );
      serviceConfig = {
        # nordvpnd needs CAP_NET_ADMIN to configure network interfaces.
        # libtelio needs CAP_NET_RAW for ping.
        AmbientCapabilities = [
          "CAP_NET_ADMIN"
          "CAP_NET_RAW"
        ];
        CapabilityBoundingSet = [
          "CAP_NET_ADMIN"
          "CAP_NET_RAW"
        ];
        DeviceAllow = [
          "/dev/net/tun rw"
        ];
        ExecStart = "${lib.getExe' nordvpn "nordvpnd"} --hosts-readonly";
        Group = cfg.group;
        KillMode = "process";
        NoNewPrivileges = "yes";
        NonBlocking = true;
        ProtectControlGroups = true;
        ProtectSystem = "strict";
        ReadWritePaths = "/tmp/";
        Restart = "on-failure";
        RestartSec = 5;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = "yes";
        RuntimeDirectory = "nordvpn";
        RuntimeDirectoryMode = "0750";
        StateDirectory = "nordvpn";
        StateDirectoryMode = "0750";
        User = cfg.user;
        WorkingDirectory = "/var/lib/nordvpn";
      };
      wantedBy = [ "default.target" ];
      wants = [ "network-online.target" ];
    };

    systemd.sockets.nordvpnd = {
      description = "NordVPN Daemon Socket";
      listenStreams = [ "/run/nordvpn/nordvpnd.sock" ];
      partOf = [ "nordvpnd.service" ];
      socketConfig = {
        DirectoryMode = "0750";
        NoDelay = true;
        SocketGroup = cfg.group;
        SocketMode = "0660";
        SocketUser = cfg.user;
      };
      wantedBy = [ "sockets.target" ];
    };

    systemd.user.services.norduserd = {
      after = [ "network-online.target" ];
      description = "NordUserD Service";
      unitConfig.ConditionGroup = cfg.group;
      serviceConfig = {
        ExecStart = lib.getExe' nordvpn "norduserd";
        NonBlocking = true;
        Restart = "on-failure";
        RestartSec = 5;
      };
      wantedBy = [ "graphical-session.target" ];
      wants = [ "network-online.target" ];
    };
  };

  meta = {
    doc = ./nordvpn.md;
    maintainers = pkgs.nordvpn.meta.maintainers;
  };
}
