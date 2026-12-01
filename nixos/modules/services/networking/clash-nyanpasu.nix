{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
{
  options.services.clash-nyanpasu = {
    enable = lib.mkEnableOption "Clash Nyanpasu and its privileged core service";
    package = lib.mkPackageOption pkgs "clash-nyanpasu" { };

    user = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "alice";
      description = ''
        The desktop account declared in `users.users` whose Clash Nyanpasu
        data and configuration the service manages. The account joins the
        `nyanpasu` group. Trust members of that group with root access because
        the service can run cores from the desktop user's data directory.
      '';
    };

    dataDir = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Absolute path to the desktop application's data directory.
        Defaults to `~/.local/share/clash-nyanpasu` for the configured user.
        Set this to match the application if it uses a custom XDG data directory.
      '';
    };

    configDir = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Absolute path to the desktop application's configuration directory.
        Defaults to `~/.config/clash-nyanpasu` for the configured user.
        Set this to match the application if it uses a custom XDG config directory.
      '';
    };

    localIpcPolicy = lib.mkOption {
      type = lib.types.enum [
        "disable"
        "prefer"
        "force"
      ];
      default = "disable";
      description = "Whether the service uses local IPC for the core's control plane.";
    };
  };

  config =
    let
      cfg = config.services.clash-nyanpasu;
      home = config.users.users.${cfg.user}.home;
      dataDir =
        if cfg.dataDir == null then "${home}/.local/share/clash-nyanpasu" else toString cfg.dataDir;
      configDir =
        if cfg.configDir == null then "${home}/.config/clash-nyanpasu" else toString cfg.configDir;
    in
    lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.user != null && cfg.user != "root" && builtins.hasAttr cfg.user config.users.users;
          message = "services.clash-nyanpasu.user must name a non-root account declared in users.users.";
        }
      ];
      environment.systemPackages = [ cfg.package ];
      users.groups.nyanpasu.members = [ cfg.user ];

      systemd.services.elaina-nyanpasu-service = {
        description = "Clash Nyanpasu privileged core service";
        wantedBy = [ "multi-user.target" ];

        unitConfig.RequiresMountsFor =
          lib.concatMapStringsSep " " (path: lib.replaceStrings [ "%" ] [ "%%" ] (builtins.toJSON path))
            [
              dataDir
              configDir
            ];

        path = [
          pkgs.coreutils
          pkgs.util-linux
          pkgs.jq
        ];
        preStart = ''
          user=${lib.escapeShellArg cfg.user}
          runuser -u "$user" -- mkdir -p -- ${
            lib.escapeShellArgs [
              dataDir
              configDir
            ]
          }

          # Match FsOwnerBindingStore: canonical data path and the user's primary UID/GID.
          data_dir=$(realpath -e -- ${lib.escapeShellArg dataDir})
          uid=$(id -u -- "$user")
          gid=$(id -g -- "$user")

          tmp="$CONFIGURATION_DIRECTORY/.native-store-owner.tmp"
          jq -n --arg d "$data_dir" --argjson u "$uid" --argjson g "$gid" \
            '{data_dir: $d, owner: {uid: $u, gid: $g}}' > "$tmp"
          mv -fT -- "$tmp" "$CONFIGURATION_DIRECTORY/native-store-owner.json"
        '';

        serviceConfig = {
          User = "root";
          Group = "root";
          StateDirectory = "nyanpasu-service";
          ConfigurationDirectory = "nyanpasu-service";
          WorkingDirectory = "/var/lib/nyanpasu-service";
          ExecStart = utils.escapeSystemdExecArgs [
            "${cfg.package}/bin/nyanpasu-service"
            "server"
            "--nyanpasu-data-dir"
            dataDir
            "--nyanpasu-config-dir"
            configDir
            "--nyanpasu-app-dir"
            "${cfg.package}/bin"
            "--local-ipc-policy"
            cfg.localIpcPolicy
            "--service"
          ];
          Restart = "on-failure";
        };
      };
    };

  meta.maintainers = pkgs.clash-nyanpasu.meta.maintainers;
}
