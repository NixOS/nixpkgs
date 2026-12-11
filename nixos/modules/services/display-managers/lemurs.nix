{
  config,
  lib,
  pkgs,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  utils,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  utils,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ...
}:
let
  cfg = config.services.displayManager.lemurs;
  settingsFormat = pkgs.formats.toml { };
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  inheritRules =
    rules:
    lib.mapAttrs (
      _: rule:
      # `name` and `args` are internal and read only (recomputed from `settings` by the submodule)
      removeAttrs rule [
        "name"
        "args"
      ]
    ) rules;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
in
{
  imports = [
    (lib.mkRemovedOptionModule [
      "services"
      "displayManager"
      "lemurs"
      "vt"
    ] "The VT is now fixed to VT1.")
  ];

  options.services.displayManager.lemurs = {
    enable = lib.mkEnableOption "" // {
      description = ''
        Whether to enable lemurs, a customizable TUI display/login manager.

        ::: {.note}
        For Wayland compositors, your user must be in the "seat" group.
        :::
      '';
    };

    package = lib.mkPackageOption pkgs "lemurs" { };

    settings = lib.mkOption {
      type = settingsFormat.type;
      default = { };
      example = lib.literalExpression ''
        {
          do_log = true;
        }
      '';
      description = ''
        Configuration for lemurs, provided as a Nix attribute set and automatically
        serialized to TOML.
        See [lemurs configuration documentation](https://github.com/coastalwhite/lemurs/blob/main/extra/config.toml) for available options.
      '';
    };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !config.services.displayManager.autoLogin.enable;
        message = ''
          lemurs doesn't support auto login.
        '';
      }
    ];

    security.pam.services.lemurs = {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      unixAuth = true;
      startSession = true;
      # See https://github.com/coastalwhite/lemurs/issues/166
      setLoginUid = false;
      enableGnomeKeyring = lib.mkDefault config.services.gnome.gnome-keyring.enable;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      useDefaultRules = false;
      rules = {
        auth = utils.pam.autoOrderRules [
          {
            name = "login";
            control = "substack";
            modulePath = "login";
          }
        ];
        account = utils.pam.autoOrderRules [
          {
            name = "login";
            control = "include";
            modulePath = "login";
          }
        ];
        password = utils.pam.autoOrderRules [
          {
            name = "login";
            control = "substack";
            modulePath = "login";
          }
        ];
        # Inherit login's session stack minus pam_loginuid
        # See https://github.com/coastalwhite/lemurs/issues/166
        session = inheritRules (
          lib.filterAttrs (name: _: name != "loginuid") config.security.pam.services.login.rules.session
        );
      };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      unixAuth = true;
      startSession = true;
      # See https://github.com/coastalwhite/lemurs/issues/166
      setLoginUid = false;
      enableGnomeKeyring = lib.mkDefault config.services.gnome.gnome-keyring.enable;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    environment.systemPackages = [ cfg.package ];

    services = {
      dbus.packages = [ cfg.package ];
      # Required for wayland with setLoginUid = false;
      seatd.enable = true;
      xserver = {
        # To enable user switching, allow lemurs to allocate displays dynamically.
        display = null;
      };
      displayManager = {
        enable = true;
        generic = {
          enable = true;
          execCmd = "exec ${lib.getExe cfg.package} --config ${settingsFormat.generate "config.toml" cfg.settings}";
        };
        # set default settings
        lemurs.settings =
          let
            desktops = config.services.displayManager.sessionData.desktops;
          in
          {
            tty = 1;
            system_shell = lib.mkDefault "${pkgs.bash}/bin/bash";
            initial_path = lib.mkDefault "/run/current-system/sw/bin";
            x11 = {
              xauth_path = lib.mkDefault "${pkgs.xauth}/bin/xauth";
              xserver_path = lib.mkDefault "${pkgs.xorg-server}/bin/X";
              xsessions_path = lib.mkDefault "${desktops}/share/xsessions";
              xsetup_path = lib.mkDefault config.services.displayManager.sessionData.wrapper;
            };
            wayland.wayland_sessions_path = lib.mkDefault "${desktops}/share/wayland-sessions";
          };
      };
    };

    systemd.services.display-manager = {
      unitConfig = {
        Wants = [ "systemd-user-sessions.service" ];
        After = [
          "systemd-user-sessions.service"
          "plymouth-quit-wait.service"
        ];
      };
      serviceConfig = {
        Type = "idle";
        # Defaults from lemurs upstream configuration
        StandardInput = "tty";
        TTYPath = "/dev/tty1";
        TTYReset = "yes";
        TTYVHangup = "yes";
        # Clear the console before starting
        TTYVTDisallocate = true;
      };
      # Don't kill a user session when using nixos-rebuild
      restartIfChanged = false;
    };
  };

  meta.maintainers = with lib.maintainers; [
    nullcube
    stunkymonkey
  ];
}
