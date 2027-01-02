{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.nym-vpn;
in
{
  options.services.nym-vpn = {
    enable = lib.mkEnableOption "the NymVPN daemon";
    package = lib.mkPackageOption pkgs "nym-vpnd" { };

    enableExcludeWrapper =
      lib.mkEnableOption "the security wrapper for `nym-exclude`, a command that runs a program outside of the VPN tunnel. Disable this option for security models where privileged (`setuid`) binaries are a concern"
      // {
        default = true;
      };

    cli = {
      enable = lib.mkEnableOption "the NymVPN command line client" // {
        default = true;
      };
      package = lib.mkPackageOption pkgs "nym-vpnc" { };
    };

    gui = {
      enable = lib.mkEnableOption "the NymVPN graphical user interface";
      package = lib.mkPackageOption pkgs "nym-vpn-app" { };
    };
  };

  config = lib.mkIf cfg.enable {
    boot.kernelModules = [ "tun" ];

    # Also provides the polkit action of the daemon.
    environment.systemPackages = [
      cfg.package
    ]
    ++ lib.optional cfg.cli.enable cfg.cli.package
    ++ lib.optional cfg.gui.enable cfg.gui.package;

    # Members of this group can control the daemon without a polkit prompt.
    users.groups.nym-vpn = { };

    security.polkit.enable = lib.mkDefault true;

    security.wrappers.nym-exclude = lib.mkIf cfg.enableExcludeWrapper {
      setuid = true;
      owner = "root";
      group = "root";
      source = lib.getExe' cfg.package "nym-exclude";
    };

    # The daemon prefers systemd-resolved for setting up the DNS servers.
    services.resolved.enable = lib.mkDefault true;

    # See https://github.com/nymtech/nym-vpn-client/blob/develop/nym-vpn-core/crates/nym-vpnd/linux/unit-scripts/nym-vpnd.service
    systemd.services.nym-vpnd = {
      description = "NymVPN daemon";
      wantedBy = [ "multi-user.target" ];
      after = [
        "NetworkManager.service"
        "systemd-resolved.service"
      ];
      startLimitBurst = 6;
      startLimitIntervalSec = 24;
      path = [
        pkgs.iproute2
        pkgs.nettools
      ]
      ++ lib.optional config.networking.resolvconf.enable config.networking.resolvconf.package;
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} -v run-as-service";
        Restart = "on-failure";
        RestartSec = 2;
        LimitCORE = 0;
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ rachyandco ];
}
