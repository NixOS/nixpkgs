{
  config,
  options,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.displayManager;
  opts = options.services.displayManager;

  toPretty = lib.generators.toPretty { };

  installedSessions =
    pkgs.runCommand "desktops"
      {
        # trivial derivation
        preferLocalBuild = true;
        allowSubstitutes = false;
      }
      ''
        mkdir -p "$out/share/"{xsessions,wayland-sessions}

        ${lib.concatMapStrings (pkg: ''
          for n in ${lib.concatStringsSep " " pkg.providedSessions}; do
            if ! test -f ${pkg}/share/wayland-sessions/$n.desktop -o \
                      -f ${pkg}/share/xsessions/$n.desktop; then
              echo "Couldn't find provided session name, $n.desktop, in session package ${pkg.name}:"
              echo "  ${pkg}"
              return 1
            fi
          done

          if test -d ${pkg}/share/xsessions; then
            ${pkgs.buildPackages.lndir}/bin/lndir ${pkg}/share/xsessions $out/share/xsessions
          fi
          if test -d ${pkg}/share/wayland-sessions; then
            ${pkgs.buildPackages.lndir}/bin/lndir ${pkg}/share/wayland-sessions $out/share/wayland-sessions
          fi
        '') cfg.sessionPackages}
      '';

  mkSessionPackage =
    id: session:
    pkgs.writeTextFile {
      name = "${id}-session";
      destination = "/share/wayland-sessions/${id}.desktop";
      text = lib.generators.toINI { } {
        "Desktop Entry" = lib.mapAttrs (
          _: value: if lib.isList value then lib.concatStringsSep ";" value else value
        ) (lib.filterAttrs (_: value: value != [ ]) session);
      };
      passthru.providedSessions = [ id ];
    };

  duplicateSessions = lib.filter (id: lib.count (name: name == id) cfg.sessionData.sessionNames > 1) (
    lib.attrNames cfg.waylandSessions
  );
in
{
  options = {
    services.displayManager = {
      enable = lib.mkEnableOption "shared display manager integration";

      hiddenUsers = lib.mkOption {
        type = with lib.types; listOf str;
        default = [ "nobody" ];
        description = ''
          A list of users which will not be shown in the display manager.
        '';
      };

      logToFile = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether the display manager redirects the output of the
          session script to {file}`~/.xsession-errors`.
        '';
      };

      logToJournal = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether the display manager redirects the output of the
          session script to the systemd journal.
        '';
      };

      # Configuration for automatic login. Common for all DM.
      autoLogin = lib.mkOption {
        type = lib.types.submodule (
          { config, options, ... }:
          {
            options = {
              enable = lib.mkOption {
                type = lib.types.bool;
                default = config.user != null;
                defaultText = lib.literalExpression "config.${options.user} != null";
                description = ''
                  Automatically log in as {option}`${options.user}`.
                '';
              };

              user = lib.mkOption {
                type = with lib.types; nullOr str;
                default = null;
                description = ''
                  User to be used for the automatic login.
                '';
              };
            };
          }
        );

        default = { };
        description = ''
          Auto login configuration attrset.
        '';
      };

      defaultSession = lib.mkOption {
        type = lib.types.nullOr (lib.types.str // { description = "session name"; });
        default = null;
        example = "gnome";
        description = ''
          Graphical session to pre-select in the session chooser (only effective for GDM, LightDM and SDDM).

          On GDM, LightDM and SDDM, it will also be used as a session for auto-login.

          Set this option to empty string to get an error with a list of currently available sessions.
        '';
      };

      waylandSessions = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule (
            { name, ... }:
            {
              freeformType =
                with lib.types;
                attrsOf (oneOf [
                  bool
                  number
                  singleLineStr
                  (listOf singleLineStr)
                ]);

              options = {
                Name = lib.mkOption {
                  type = lib.types.singleLineStr;
                  default = name;
                  defaultText = lib.literalMD "the attribute name";
                  example = "Firefox kiosk";
                  description = "Name of the session shown by the display manager.";
                };

                Exec = lib.mkOption {
                  type = lib.types.singleLineStr;
                  example = "cage -- firefox --kiosk";
                  description = ''
                    Command that starts the session.

                    Some display managers run the command in a shell, while others only split it into arguments.
                    To use shell syntax, set this option to the path of a script.
                  '';
                };

                DesktopNames = lib.mkOption {
                  type = lib.types.listOf lib.types.singleLineStr;
                  default = [ ];
                  example = [
                    "GNOME-Flashback"
                    "GNOME"
                  ];
                  description = ''
                    Names that identify the desktop environment.
                    Most display managers set {env}`XDG_CURRENT_DESKTOP` from this list.
                    Programs such as `xdg-desktop-portal` use the variable to select their configuration.

                    Some compositors, such as Hyprland, set the variable themselves if it is unset.
                  '';
                };
              };

              config = {
                Type = lib.mkDefault "Application";
              };
            }
          )
        );
        default = { };
        example = {
          kiosk = {
            Name = "Firefox kiosk";
            Exec = "cage -- firefox --kiosk";
          };
        };
        description = ''
          Wayland sessions to offer in the display manager.
          The attribute name identifies the session in options such as {option}`${opts.defaultSession}`.

          Each session accepts any key of the [Desktop Entry Specification](https://specifications.freedesktop.org/desktop-entry/latest/recognized-keys.html), as well as custom keys such as `X-GDM-SessionRegisters`.

          To add a session file that a package already provides, use {option}`${opts.sessionPackages}`.
          To add an X11 session, use {option}`services.xserver.displayManager.session`.
        '';
      };

      sessionData = lib.mkOption {
        description = "Data exported for display managers’ convenience";
        internal = true;
        default = { };
      };

      sessionPackages = lib.mkOption {
        type = lib.types.listOf (
          lib.types.addCheck lib.types.package (
            p: p ? providedSessions && p.providedSessions != [ ] && lib.all lib.isString p.providedSessions
          )
          // {
            description = "package with provided sessions";
            descriptionClass = "composite";
          }
        );
        default = [ ];
        description = ''
          A list of packages containing x11 or wayland session files to be passed to the display manager.
        '';
      };
    };
  };

  imports = [
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "autoLogin" ]
      [ "services" "displayManager" "autoLogin" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "defaultSession" ]
      [ "services" "displayManager" "defaultSession" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "hiddenUsers" ]
      [ "services" "displayManager" "hiddenUsers" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "job" "environment" ]
      [ "services" "displayManager" "environment" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "job" "execCmd" ]
      [ "services" "displayManager" "execCmd" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "job" "logToFile" ]
      [ "services" "displayManager" "logToFile" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "job" "logToJournal" ]
      [ "services" "displayManager" "logToJournal" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "job" "preStart" ]
      [ "services" "displayManager" "preStart" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "sessionData" ]
      [ "services" "displayManager" "sessionData" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "xserver" "displayManager" "sessionPackages" ]
      [ "services" "displayManager" "sessionPackages" ]
    )
  ];

  config = lib.mkMerge [
    {
      services.displayManager.sessionPackages = lib.mapAttrsToList mkSessionPackage cfg.waylandSessions;
    }
    (lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.autoLogin.enable -> cfg.autoLogin.user != null;
          message = ''
            `${opts.autoLogin}.enable` requires `${opts.autoLogin}.user` to be set
          '';
        }
        {
          assertion = duplicateSessions == [ ];
          message = ''
            `${opts.waylandSessions}` defines sessions that `${opts.sessionPackages}` already provides:
                ${lib.concatMapStringsSep "\n    " toPretty duplicateSessions}
            Use different attribute names for them.
          '';
        }
        {
          assertion = cfg.defaultSession == null || lib.elem cfg.defaultSession cfg.sessionData.sessionNames;
          message = ''
            Default graphical session, ${toPretty cfg.defaultSession}, not found. Definitions:${lib.options.showDefs opts.defaultSession.definitionsWithLocations}.
            Valid names for `${opts.defaultSession}` are:
                ${lib.concatMapStringsSep "\n    " toPretty cfg.sessionData.sessionNames}
          '';
        }
      ];

      # Make xsessions and wayland sessions available in XDG_DATA_DIRS
      # as some programs have behavior that depends on them being present
      environment.sessionVariables.XDG_DATA_DIRS = lib.mkIf (cfg.sessionPackages != [ ]) [
        "${cfg.sessionData.desktops}/share"
      ];

      services.displayManager.sessionData = {
        desktops = installedSessions;
        sessionNames = lib.concatMap (p: p.providedSessions) cfg.sessionPackages;
        # We do not want to force users to set defaultSession when they have only single DE.
        autologinSession =
          if cfg.defaultSession != null then
            cfg.defaultSession
          else if cfg.sessionData.sessionNames != [ ] then
            lib.head cfg.sessionData.sessionNames
          else
            null;
      };
    })
  ];
}
