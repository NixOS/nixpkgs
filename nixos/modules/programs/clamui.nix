{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.clamui;
in
{
  options.programs.clamui = {
    enable = lib.mkEnableOption "ClamUI, a desktop interface for ClamAV, with its privileged helper and polkit policy";

    package = lib.mkPackageOption pkgs "clamui" { };
  };

  config = lib.mkIf cfg.enable {
    # ClamAV itself stays under `services.clamav`, which ClamUI shows read-only.
    environment.systemPackages = [
      cfg.package
      config.services.clamav.package
    ];

    # The GUI runs its privileged helper through pkexec, and polkit finds the
    # policy for it in the system profile.
    security.polkit = {
      enable = true;
      enablePkexecWrapper = lib.mkDefault true;
    };
  };

  meta.maintainers = with lib.maintainers; [ Pdzly ];
}
