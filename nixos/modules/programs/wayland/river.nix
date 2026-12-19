{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.river;

  # TODO: iirc river has its own config for launching the window manager. Maybe explore using that instead...?

  riverInit = pkgs.writeShellScript "river-init" ''
    # Inside this script we have already setup our wayland environment
    # ie: WAYLAND_DISPLAY = 1

    # Updates the activation environment with the system variables that
    # were presumably set by river
    # https://dbus.freedesktop.org/doc/dbus-update-activation-environment.1.html
    ${lib.getExe' pkgs.dbus "dbus-update-activation-environment"} --systemd \
      WAYLAND_DISPLAY XDG_CURRENT_DESKTOP

    exec ${lib.getExe cfg.windowManager}
  '';

  riverSession =
    pkgs.writeTextFile {
      name = "river-session";
      destination = "/share/wayland-sessions/river.desktop";
      text = ''
        [Desktop Entry]
        Name=${lib.getName cfg.windowManager}
        Comment=River Wayland compositor
        Exec=${lib.getExe cfg.package} -c ${riverInit}
        Type=Application
        DesktopNames=river
        DesktopNames=${lib.getName cfg.windowManager}
      '';
    }
    // {
      providedSessions = [ "river" ];
    };
in
{
  options.programs.river = {
    enable = lib.mkEnableOption "River, a non-monolithic Wayland compositor";

    package = lib.mkPackageOption pkgs "river" { };

    # TODO: verify an error is raised if no window manager is provided
    windowManager = lib.mkOption {
      type = lib.types.package;
      example = lib.literalExpression "pkgs.rill";
      description = ''
        Window manager to launch alongside River.
      '';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [
          cfg.package
          cfg.windowManager
        ];

        services.displayManager.sessionPackages = [ riverSession ];

        xdg.portal.config.river = {
          default = lib.mkDefault [ "gtk" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
        };
      }

      (import ./wayland-session.nix {
        inherit lib pkgs;
      })
    ]
  );

  meta.maintainers = with lib.maintainers; [ evanwporter ];
}
