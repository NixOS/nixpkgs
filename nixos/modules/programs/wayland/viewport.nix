{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.viewport;
in
{
  options.programs.viewport = {
    enable = lib.mkEnableOption "Viewport, a Wayland compositor whose shell is rendered by a web engine";

    package = lib.mkPackageOption pkgs "viewport" {
      example = ''pkgs.viewport.override { shellBackend = "webkitgtk"; }'';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [ cfg.package ];

        services = {
          displayManager.sessionPackages = [ cfg.package ];
          seatd.enable = lib.mkDefault true;
          gnome.at-spi2-core.enable = lib.mkDefault true;
        };

        systemd.packages = [ cfg.package ];

        security.pam.services.viewport = { };

        xdg.portal = {
          enable = lib.mkDefault true;
          extraPortals = [ cfg.package ];
          configPackages = [ cfg.package ];
        };
      }

      (import ./wayland-session.nix {
        inherit lib pkgs;
        enableWlrPortal = true;
        enableXWayland = true;
      })
    ]
  );

  meta.maintainers = with lib.maintainers; [ codebam ];
}
