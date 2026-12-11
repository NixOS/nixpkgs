{
  config,
  lib,
  pkgs,
  ...
}:
let
  common = import ./common.nix { inherit lib pkgs; };
  cfg = config.services.mautrix-telegram;
in
{
  imports = [
    (common.mkBridge {
      nixosConfig = config;
      name = "telegram";
      description = "Mautrix-Telegram, a Matrix-Telegram hybrid puppeting/relaybot bridge";
      extraPackages = [ pkgs.lottieconverter ];
      extraAssertions = [
        {
          assertion =
            !(cfg.settings ? telegram)
            && !(cfg.settings ? bridge.relaybot)
            && !(builtins.isString (cfg.settings.appservice.database or null));
          message = ''
            services.mautrix-telegram.settings still contains Python bridge options
            (telegram, bridge.relaybot, or a string appservice.database). Migrate the
            database with mautrix-telegram 26.04–26.09 before starting 26.11 and
            configure the Go bridge using network and database.{type,uri}.
          '';
        }
      ];
      defaultSettings = {
        network.displayname_template = "{{ if .Deleted }}Deleted account {{ .UserID }}{{ else }}{{ .FullName }}{{ end }}";
        bridge = {
          command_prefix = "!tg";
          relay.enabled = true;
          permissions."*" = "relay";
        };
        appservice = {
          port = 29317;
          id = "telegram";
          bot = {
            username = "telegrambot";
            displayname = "Telegram Bridge Bot";
          };
          username_template = "telegram_{{.}}";
        };
      };
      settingsDescription = ''
        {file}`config.yaml` configuration as a Nix attribute set.
        Configuration options should match those described in the example configuration.
        Get an example configuration by executing `mautrix-telegram -c example.yaml --generate-example-config`.
        Secret tokens (including MTProto API credentials `network.api_id` and `network.api_hash`)
        should be specified using {option}`environmentFiles` instead of this world-readable
        attribute set. Reference the API ID with `json::$TELEGRAM_API_ID` to read
        it as an integer, and the API hash with `$TELEGRAM_API_HASH` to keep it a string.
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
          network = {
            api_id = "json::$TELEGRAM_API_ID";
            api_hash = "$TELEGRAM_API_HASH";
          };
        }
      '';
      settingsDefaultText = lib.literalMD ''
        Default `sqlite3-fk-wal` database under `dataDir`, appservice listening on
        `127.0.0.1:29317` (`http://127.0.0.1:<port>`), stdout logging, and
        `bridge.permissions."*" = "relay"`.
      '';
      meta = {
        doc = ./telegram.md;
        maintainers = with lib.maintainers; [
          eymeric
          euxane
          vskilet
        ];
      };
    })
  ];

  # The old NixOS module generated this file for SQLite and PostgreSQL alike.
  # Do not open the database to determine whether the operator migrated it.
  systemd.services.mautrix-telegram = lib.mkIf cfg.enable {
    serviceConfig.ExecCondition = [
      (pkgs.writeShellScript "mautrix-telegram-check-migration" ''
        if [ -e config.json ]; then
          echo "Found legacy $PWD/config.json. Back up the bridge and migrate the Python database using mautrix-telegram 26.04–26.09. After verifying the migration, archive config.json outside the data directory and start the service again." >&2
          exit 1
        fi
      '')
    ];
  };
}
