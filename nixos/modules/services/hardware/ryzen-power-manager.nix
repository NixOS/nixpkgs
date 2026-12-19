{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.ryzen-power-manager;
in
{
  options.services.ryzen-power-manager = {
    enable = lib.mkEnableOption "ryzen-power-manager, power limits for AMD Ryzen mobile APUs";

    package = lib.mkPackageOption pkgs "ryzen-power-manager" { };

    iomemRelaxed = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Add `iomem=relaxed` to the kernel command line, so ryzenadj can reach
        the SMU through {file}`/dev/mem`. Not needed with
        [](#opt-hardware.cpu.amd.ryzen-smu.enable); kernel lockdown under
        Secure Boot blocks it.
      '';
    };

    tray.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to start tdp-tray in every graphical session.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    systemd.packages = [ cfg.package ];
    systemd.services.tdpd.wantedBy = [ "multi-user.target" ];
    systemd.user.services.tdp-tray.wantedBy = lib.mkIf cfg.tray.enable [ "graphical-session.target" ];
    environment.etc."xdg/autostart/tdp-tray.desktop" = lib.mkIf cfg.tray.enable {
      source = "${cfg.package}/share/ryzen-power-manager/tdp-tray.desktop";
    };

    # Members may use tdpd's socket: users.users.<name>.extraGroups = [ "tdp" ];
    users.groups.tdp = { };
    security.polkit.enable = true;
    boot.kernelParams = lib.mkIf cfg.iomemRelaxed [ "iomem=relaxed" ];

    # tdp-gui saves the config through tdpctl, so it must be a writable file,
    # not a link into the store; the default is copied once.
    systemd.tmpfiles.rules = [
      "d /etc/ryzen-power-manager 0755 root root -"
      "C /etc/ryzen-power-manager/config.toml - - - - ${cfg.package}/share/ryzen-power-manager/config.toml"
      "z /etc/ryzen-power-manager/config.toml 0644 root root -"
    ];
  };

  meta.maintainers = with lib.maintainers; [ iceyio ];
}
