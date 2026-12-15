{
  config,
  lib,
  pkgs,
  ...
}:
let
  common = import ./common.nix { inherit lib pkgs; };
  cfg = config.services.mautrix-discord;
  databaseDir = "/var/lib/mautrix-discord";
in
{
  imports = [
    (common.mkBridge {
      nixosConfig = config;
      name = "discord";
      schema = "legacy";
      description = "Mautrix-Discord, a Matrix-Discord puppeting/relaybot bridge";
      extraPackages = [ pkgs.lottieconverter ];
      defaultSettings = {
        appservice = {
          port = 29334;
          id = "discord";
          database = {
            type = "sqlite3";
            uri = "file:${databaseDir}/mautrix-discord.db?_txlock=immediate";
          };
          bot = {
            username = "discordbot";
            displayname = "Discord bridge bot";
            avatar = "mxc://maunium.net/nIdEykemnwdisvHbpxflpDlC";
          };
        };
        bridge.permissions."*" = "relay";
      };
      settingsDescription = ''
        {file}`config.yaml` configuration as a Nix attribute set.

        Configuration options should match those described in
        [example-config.yaml](https://github.com/mautrix/discord/blob/main/example-config.yaml).

        Secret tokens should be specified using {option}`environmentFiles`
        instead of this world-readable attribute set.
      '';
      settingsExample = lib.literalExpression ''
        {
          homeserver = {
            address = "http://localhost:8008";
            domain = "example.com";
          };

          bridge.permissions = {
            "example.com" = "user";
            "@admin:example.com" = "admin";
          };
        }
      '';
      settingsDefaultText = lib.literalMD ''
        Default SQLite database under `/var/lib/mautrix-discord`, appservice listening on
        `127.0.0.1:29334`, stdout logging, and
        `bridge.permissions."*" = "relay"`.
      '';
      meta = {
        doc = ./discord.md;
        maintainers = with lib.maintainers; [
          eymeric
          mistyttm
        ];
      };
    })
  ];

  # Older configurations could move the runtime files without moving SQLite.
  systemd.services.mautrix-discord =
    lib.mkIf
      (
        cfg.enable
        && common.resolveDataDir cfg.dataDir != databaseDir
        && lib.hasPrefix "file:${databaseDir}/" cfg.settings.appservice.database.uri
      )
      {
        serviceConfig = {
          StateDirectory = [ "mautrix-discord" ];
          StateDirectoryMode = "0750";
        };
      };
}
