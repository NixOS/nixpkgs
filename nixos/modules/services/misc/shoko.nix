{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkOption
    types
    mkIf
    mkEnableOption
    mkPackageOption
    getExe
    optionalString
    concatMapStrings
    escapeShellArg
    unique
    ;

  cfg = config.services.shoko;

  # Shoko upgrades plugins on start, except for pinned ones.
  pinPlugin =
    plugin:
    pkgs.symlinkJoin {
      inherit (plugin) name;
      paths = [ "${plugin}/lib/${plugin.pname}" ];
      postBuild = "touch $out/.pinned";
    };
in
{
  options = {
    services.shoko = {
      enable = mkEnableOption "Shoko";

      package = mkPackageOption pkgs "shoko" { };
      webui = mkPackageOption pkgs "shoko-webui" { nullable = true; };
      plugins = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = ''
          The plugins to install.

          Plugins installed through Shoko's own plugin manager are kept
          alongside these.
        '';
      };

      openFirewall = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Open ports in the firewall for the ShokoAnime api and web interface.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [ 8111 ];

    systemd.services.shoko = {
      description = "Shoko Server";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      # Not that it should be done, but this makes it easier to override the
      # StateDirectory option, if the user really wants to.
      environment.SHOKO_HOME = "/var/lib/${config.systemd.services.shoko.serviceConfig.StateDirectory}";

      # The rm calls are here, because it's pretty easy to get into a situation
      # where those directories are created imperatively, in which case the ln
      # calls (along with the service) would just fail.
      preStart =
        optionalString (cfg.webui != null) ''
          rm -rf "$STATE_DIRECTORY/webui"
          ln -s '${cfg.webui}' "$STATE_DIRECTORY/webui"
        ''
        + ''
          # This module used to link the whole directory from the Nix store.
          if [ -L "$STATE_DIRECTORY/plugins" ]; then
            rm "$STATE_DIRECTORY/plugins"
          fi
          mkdir -p "$STATE_DIRECTORY/plugins"

          # Only remove the plugins linked from the Nix store.
          find "$STATE_DIRECTORY/plugins" -maxdepth 1 -type l -lname '${builtins.storeDir}/*' -delete
        ''
        + concatMapStrings (plugin: ''
          ln -sT ${escapeShellArg (pinPlugin plugin)} "$STATE_DIRECTORY/plugins/"${escapeShellArg plugin.name}
        '') (unique cfg.plugins);

      serviceConfig = {
        Type = "simple";

        DynamicUser = true;
        StateDirectory = "shoko";
        StateDirectoryMode = 750;

        ExecStart = getExe cfg.package;
        Restart = "on-failure";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ nanoyaki ];
}
