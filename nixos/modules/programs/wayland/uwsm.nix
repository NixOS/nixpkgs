{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.uwsm;

  # Helper function to create desktop entry files for UWSM-managed compositors
  mk_uwsm_desktop_entry =
    opts:
    (pkgs.writeTextFile {
      name = "${opts.name}-uwsm";
      text = ''
        [Desktop Entry]
        Name=${opts.prettyName} (UWSM)
        Comment=${opts.comment}
        Exec=${lib.getExe cfg.package} start -F -- ${opts.binPath} ${lib.strings.escapeShellArgs opts.extraArgs}
        Type=Application
      '';
      destination = "/share/wayland-sessions/${opts.name}-uwsm.desktop";
      derivationArgs = {
        passthru.providedSessions = [ "${opts.name}-uwsm" ];
      };
    });

  desktopEntries = lib.mapAttrsToList (
    name: value:
    mk_uwsm_desktop_entry {
      inherit name;
      inherit (value)
        prettyName
        comment
        binPath
        extraArgs
        ;
    }
  ) cfg.waylandCompositors;

  sessionServices = [
    "wayland-wm@"
    "wayland-session-bindpid@"
    "wayland-wm-env@"
  ];
in
{
  options.programs.uwsm = {
    enable = lib.mkEnableOption ''
      uwsm, which wraps standalone Wayland compositors with a set
      of Systemd units on the fly. This essentially
      binds the wayland compositor into `graphical-session-pre.target`,
      `graphical-session.target`, `xdg-desktop-autostart.target`.

      This is useful for Wayland compositors like Hyprland, Sway, Wayfire,
      etc. that do not start these targets and services on their own.

      ::: {.note}
      You must configure `waylandCompositors` suboptions as well
      so that UWSM knows which compositors to manage.

      Additionally, this by default uses `dbus-broker` as the dbus
      implementation for better compatibility. If you dislike this behavior
      you can set `services.dbus.implementation = lib.mkForce "dbus"`
      in your configuration.
      :::

      If you are having trouble starting a service that depends on
      `graphical-session.target`, while using a WM, enabling this option
      might help
    '';
    package = lib.mkPackageOption pkgs "uwsm" { };

    waylandCompositors = lib.mkOption {
      description = ''
        Configuration for UWSM-managed Wayland Compositors. This
        creates a desktop entry file which will be used by Display
        Managers like GDM, to allow starting the UWSM managed session.
      '';
      type = lib.types.attrsOf (
        lib.types.submodule (
          { ... }:
          {
            options = {
              prettyName = lib.mkOption {
                type = lib.types.str;
                description = "The full name of the desktop entry file.";
                example = "ExampleWaylandCompositor";
              };
              comment = lib.mkOption {
                type = lib.types.str;
                description = "The comment field of the desktop entry file.";
                default = "An intelligent Wayland compositor managed by UWSM.";
              };
              binPath = lib.mkOption {
                type = lib.types.path;
                description = ''
                  The wayland-compositor binary path that will be called by UWSM.

                  It is recommended to use the `/run/current-system/sw/bin/` path
                  instead of `lib.getExe pkgs.<compositor>` to avoid version mismatch
                  of the compositor used by UWSM and the one installed in the system.
                '';
                example = "/run/current-system/sw/bin/ExampleCompositor";
              };
              extraArgs = lib.mkOption {
                type = with lib.types; listOf str;
                default = [ ];
                description = ''
                  Extra command-line arguments pass to to the compsitor.
                '';
              };
            };
          }
        )
      );
      example = lib.literalExpression ''
        hyprland = {
          prettyName = "Hyprland";
          comment = "Hyprland compositor managed by UWSM";
          binPath = "/run/current-system/sw/bin/Hyprland";
        };
        sway = {
          prettyName = "Sway";
          comment = "Sway compositor managed by UWSM";
          binPath = "/run/current-system/sw/bin/sway";
        };
      '';
      default = { };
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [ cfg.package ];
        systemd.packages = [ cfg.package ];
        environment.pathsToLink = [
          "/share/uwsm"
          "/share/wayland-sessions"
        ];

        # UWSM recommends dbus broker for better compatibility
        services.dbus.implementation = "broker";

        # The login shell that starts uwsm exports these guards. In the user
        # manager, they would make the login shells of user services skip
        # set-environment and keep the minimal PATH of their units.
        environment.etc."xdg/uwsm/env.d/nixos".text = ''
          export UWSM_NEVER_EXPORT_VARNAMES="''${UWSM_NEVER_EXPORT_VARNAMES}''${UWSM_NEVER_EXPORT_VARNAMES:+ }__ETC_PROFILE_DONE __NIXOS_SET_ENVIRONMENT_DONE"
        '';

        # Restarting these kills the graphical session, same treatment as the
        # display-manager modules.
        systemd.user.services = lib.genAttrs sessionServices (_: {
          restartIfChanged = false;
          # Defining the units here generates drop-ins; without this they
          # would carry the NixOS default Environment="PATH=coreutils:…",
          # clobbering the PATH that uwsm imported into the user manager
          # and breaking spawn actions that rely on it.
          enableDefaultPath = false;
        });
      }

      (lib.mkIf (cfg.waylandCompositors != { }) {
        environment.systemPackages = desktopEntries;
        services.displayManager.sessionPackages = desktopEntries;
      })
    ]
  );

  meta.maintainers = with lib.maintainers; [
    johnrtitor
    kai-tub
  ];
}
