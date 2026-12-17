{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.dwl;
in
{
  options.programs.dwl = {
    enable = lib.mkEnableOption ''
      Dwl is a compact, hackable compositor for Wayland based on wlroots.
      You can manually launch Dwl by executing "exec dwl" on a TTY.
    '';

    package = lib.mkPackageOption pkgs "dwl" {
      example = ''
        # Lets apply bar patch from:
        # https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/bar
        (pkgs.dwl.override {
          configH = ./dwl-config.h;
        }).overrideAttrs (oldAttrs: {
          buildInputs =
            oldAttrs.buildInputs or []
            ++ [
              pkgs.libdrm
              pkgs.fcft
            ];
          patches = oldAttrs.patches or [] ++ [
            ./bar-0.7.patch
          ];
        });
      '';
    };

    extraSessionCommands = lib.mkOption {
      default = "";
      type = lib.types.lines;
      description = ''
        Shell commands executed just before dwl is started.
      '';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [ cfg.package ];

        # Create systemd target for dwl session
        systemd.user.targets.dwl-session = {
          description = "dwl compositor session";
          documentation = [ "man:systemd.special(7)" ];
          bindsTo = [ "graphical-session.target" ];
          wants = [ "graphical-session-pre.target" ];
          after = [ "graphical-session-pre.target" ];
        };

        # Create wrapper script for dwl
        environment.etc."xdg/dwl-session" = {
          text = ''
            #!${pkgs.runtimeShell}
            # Import environment variables
            ${cfg.extraSessionCommands}
            # Start dwl, then set up the systemd user environment once dwl
            # has actually set WAYLAND_DISPLAY (see dwl(1) -s), instead of
            # importing it before dwl exists.
            exec ${lib.getExe cfg.package} -s "systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP; systemctl --user start dwl-session.target"
          '';
          mode = "0755"; # Make it executable
        };

        # Create desktop entry for display managers
        services.displayManager.sessionPackages =
          let
            dwlDesktopFile = pkgs.writeTextFile {
              name = "dwl-desktop-entry";
              destination = "/share/wayland-sessions/dwl.desktop";
              text = ''
                [Desktop Entry]
                Name=dwl
                Comment=Dynamic window manager for Wayland
                Exec=/etc/xdg/dwl-session
                Type=Application
                DesktopNames=dwl
              '';
            };

            dwlSession = pkgs.symlinkJoin {
              name = "dwl-session";
              paths = [ dwlDesktopFile ];
              passthru.providedSessions = [ "dwl" ];
            };
          in
          [ dwlSession ];

        # Configure XDG portal for dwl
        xdg.portal.config.dwl.default = lib.mkDefault [
          "wlr"
          "gtk"
        ];
      }
      (import ./wayland-session.nix { inherit lib pkgs; })
    ]
  );

  meta.maintainers = with lib.maintainers; [
    gurjaka
    evanwporter
  ];
}
