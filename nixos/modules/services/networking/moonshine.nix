{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.moonshine;
  tomlFormat = pkgs.formats.toml { };
  configFile = tomlFormat.generate "moonshine-config.toml" cfg.settings;
in
{
  options.services.moonshine = {
    enable = lib.mkEnableOption "Moonshine, a headless game streaming server for Moonlight clients";

    package = lib.mkPackageOption pkgs "moonshine" { };

    user = lib.mkOption {
      type = lib.types.nonEmptyStr;
      example = "alice";
      description = ''
        User under which to run Moonshine. The user must be declared separately
        in {option}`users.users`. Lingering is enabled automatically so the
        server can run without an active login session.
      '';
    };

    settings = lib.mkOption {
      type = tomlFormat.type;
      default = { };
      example = lib.literalExpression /* nix */ ''
        {
          name = "my-desktop";
          address = "0.0.0.0";
          application = [
            {
              title = "Steam";
              command = [ "steam" "-steamos3" "steam://open/bigpicture" ];
              steam_integration = true;
            }
          ];
          application_scanner = [
            {
              type = "steam";
              library = "$HOME/.local/share/Steam";
              command = [ "steam" "-steamos3" "-bigpicture" "steam://rungameid/{game_id}" ];
            }
          ];
        }
      '';
      description = ''
        Moonshine configuration, generated as a TOML file in the Nix store.
        See <https://github.com/hgaiser/moonshine/blob/main/moonshine-core/src/config.rs>
        for the available settings and <https://github.com/hgaiser/moonshine#configuration> for some examples.

        Do not leave this option empty: Moonshine's upstream defaults configure
        Steam at {file}`/usr/bin/steam`, which does not exist on NixOS. Define
        at least `application` with an executable in the Nix store, as shown in
        the example. Setting `application` explicitly is sufficient;
        `application_scanners` may be omitted.

        Moonshine stores {file}`cert.pem` and {file}`key.pem` in
        {file}`~/.config/moonshine/`, and paired-client state in
        {file}`~/.local/share/moonshine/state.toml` for the configured user.

        Since the service runs without a desktop session, its notification
        action cannot reliably open the pairing page. Pair clients by visiting
        {file}`http://<host>:47989/pin` in a browser instead.
      '';
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.steam ]";
      description = ''
        Packages added to the service's {env}`PATH` for applications launched
        by Moonshine.
      '';
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        MESA_VK_DEVICE_SELECT = "10de:25a2!";
      };
      description = ''
        Environment variables set for Moonshine.

        ::: {.note}
        Those are not inherited by launched applications.
        :::
      '';
    };

    firewallInterfaces = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "tailscale0"
        "wg0"
      ];
      description = ''
        Network interfaces on which to open the Moonlight/GameStream ports.
        The ports are not opened when this list is empty.
        Moonshine is not designed for use on public networks. Do not expose Moonshine ports directly to the internet. See https://github.com/hgaiser/moonshine#security
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.hasAttr cfg.user config.users.users;
        message = "services.moonshine.user refers to undeclared user '${cfg.user}'.";
      }
      {
        assertion = config.security.allowUserNamespaces;
        message = "moonshine requires unprivileged user namespaces for bubblewrap.";
      }
    ];

    boot.kernelModules = [
      "uhid"
      "cuse" # used by Moonshine's uinput proxy
    ]
    ++ lib.optional (cfg.settings.usb.enabled or false) "vhci-hcd";

    environment.systemPackages = [ cfg.package ];

    hardware = {
      # Make the implicit WSI Vulkan layer available to launched applications.
      graphics = {
        enable = true;
        extraPackages = [ cfg.package ];
      };

      uinput.enable = true;
    };

    networking.firewall.interfaces = lib.genAttrs cfg.firewallInterfaces (_: {
      allowedTCPPorts = [
        (cfg.settings.ui.port or 47990) # web ui
        (cfg.settings.webserver.port_https or 47984)
        (cfg.settings.webserver.port or 47989)
        (cfg.settings.stream.port or 48010)
      ];
      allowedUDPPorts = [
        5353 # moonshine has an embedded mDNS responder that does not conflict with avahi
        (cfg.settings.ui.port or 47990) # browser streaming
        (cfg.settings.stream.video.port or 47998)
        (cfg.settings.stream.control.port or 47999)
        (cfg.settings.stream.audio.port or 48000)
        (cfg.settings.stream.audio.microphone_port or 48001)
      ];
    });

    security.polkit.enable = true;

    services.udev.packages = [ cfg.package ];

    systemd = {
      packages = [ cfg.package ];

      services."moonshine@${cfg.user}" = {
        overrideStrategy = "asDropin";
        wantedBy = [ "multi-user.target" ];
        path = cfg.extraPackages;
        environment = cfg.environment;
        serviceConfig = {
          ExecStart = [
            ""
            "${lib.getExe' cfg.package "start-moonshine.sh"} ${configFile}"
          ];
          SupplementaryGroups = [
            "input"
            "uinput"
          ];
        };
      };
    };

    users = {
      groups.moonshine = { };
      users.${cfg.user}.linger = true;
    };
  };
}
