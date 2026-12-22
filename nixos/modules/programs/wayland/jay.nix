{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.jay;
in
{
  options.programs.jay = {
    enable = lib.mkEnableOption "Jay, a Wayland compositor";

    package = lib.mkPackageOption pkgs "jay" { };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [
          cfg.package
        ];

        services.displayManager = {
          sessionPackages = [ cfg.package ];
        };

        xdg.portal = {
          enable = lib.mkDefault true;
          extraPortals = [ cfg.package ];
          configPackages = [ cfg.package ];
        };
      }
    ]
  );

  meta.maintainers = with lib.maintainers; [
    evilboi123
    uku3lig
  ];
}
