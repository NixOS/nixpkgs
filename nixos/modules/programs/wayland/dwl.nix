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
      Enable dwl, a compact, hackable compositor for Wayland based on
      wlroots. To use this module launch dwl through `wayland-sessions`
      and optionally enable `xdg.portal` to use its portal configuration.
    '';

    package = lib.mkPackageOption pkgs "dwl" {
      example = ''
        # Lets apply the bar patch from:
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
            ./bar-0.9.patch
          ];
        });
      '';
    };

    extraSessionCommands = lib.mkOption {
      default = ''
        # Set desktop environment.
        export XDG_CURRENT_DESKTOP=dwl
      '';
      type = lib.types.lines;
      description = ''
        Shell commands executed just before dwl is started.
      '';
    };

    startupCommand = lib.mkOption {
      default = "${pkgs.systemd}/bin/systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP; ${pkgs.systemd}/bin/systemctl --user start dwl-session.target";
      defaultText = lib.literalExpression ''"''${pkgs.systemd}/bin/systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP; ''${pkgs.systemd}/bin/systemctl --user start dwl-session.target"'';
      type = lib.types.nullOr lib.types.str;
      description = ''
        Specify the startup command passed to `dwl -s`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    # Create systemd target for dwl session
    systemd.user.targets.dwl-session = {
      description = "dwl compositor session";
      documentation = [ "man:systemd.special(7)" ];
      bindsTo = [ "graphical-session.target" ];
      wants = [ "graphical-session-pre.target" ];
      after = [ "graphical-session-pre.target" ];
    };

    # Create desktop entry for display managers
    services.displayManager.sessionPackages =
      let
        dwlStartCommand = lib.escapeShellArgs (
          [
            (lib.getExe cfg.package)
          ]
          ++ lib.optionals (cfg.startupCommand != null) [
            "-s"
            cfg.startupCommand
          ]
        );

        dwlWrapper = pkgs.writeShellScript "dwl-wrapper" ''
          # Extra session commands
          ${cfg.extraSessionCommands}
          # Start dwl (See dwl(1) -s for setting up the user
          # environment once dwl has actually set WAYLAND_DISPLAY).
          exec ${dwlStartCommand}
        '';

        dwlSession =
          (pkgs.writeTextDir "/share/wayland-sessions/dwl.desktop" ''
            [Desktop Entry]
            Name=dwl
            Comment=dwm for Wayland
            Exec=${dwlWrapper}
            Type=Application
          '').overrideAttrs
            (_: {
              passthru.providedSessions = [ "dwl" ];
            });
      in
      [ dwlSession ];

    # Configure XDG portal for dwl (minimal configuration)
    xdg.portal.config.dwl.default = lib.mkDefault [
      "wlr"
      "gtk"
    ];
  };

  meta.maintainers = with lib.maintainers; [ gurjaka ];
}
