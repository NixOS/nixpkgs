{
  config,
  lib,
  pkgs,
  ...
}:
let
  common = import ./common.nix { inherit lib pkgs; };
  cfg = config.services.mautrix-telegram;

  legacySettings = [
    {
      path = [ "telegram" ];
      replacement = "settings.network";
    }
    {
      path = [
        "appservice"
        "database"
      ];
      replacement = "settings.database";
    }
    {
      path = [
        "appservice"
        "database_opts"
      ];
      replacement = "settings.database";
    }
    {
      path = [
        "appservice"
        "provisioning"
      ];
      replacement = "settings.provisioning";
    }
    {
      path = [
        "appservice"
        "public"
      ];
      replacement = "settings.public_media";
    }
    {
      path = [
        "appservice"
        "bot_username"
      ];
      replacement = "settings.appservice.bot.username";
    }
    {
      path = [
        "appservice"
        "bot_displayname"
      ];
      replacement = "settings.appservice.bot.displayname";
    }
    {
      path = [
        "appservice"
        "bot_avatar"
      ];
      replacement = "settings.appservice.bot.avatar";
    }
    {
      path = [
        "bridge"
        "relaybot"
      ];
      replacement = "settings.bridge.relay";
    }
    {
      path = [
        "bridge"
        "encryption"
      ];
      replacement = "settings.encryption";
    }
    {
      path = [
        "bridge"
        "login_shared_secret_map"
      ];
      replacement = "settings.double_puppet.secrets";
    }
    {
      path = [
        "bridge"
        "double_puppet_server_map"
      ];
      replacement = "settings.double_puppet.servers";
    }
    {
      path = [
        "bridge"
        "double_puppet_allow_discovery"
      ];
      replacement = "settings.double_puppet.allow_discovery";
    }
    {
      path = [
        "bridge"
        "username_template"
      ];
      replacement = "settings.appservice.username_template";
    }
    {
      path = [
        "bridge"
        "displayname_template"
      ];
      replacement = "settings.network.displayname_template";
    }
  ];

  legacyLoggingKeys = [
    "version"
    "formatters"
    "handlers"
    "loggers"
    "root"
  ];

  presentLegacyLoggingKeys = lib.filter (k: cfg.settings.logging or { } ? ${k}) legacyLoggingKeys;

  legacyPermissions = lib.filterAttrs (
    _: v:
    lib.elem v [
      "relaybot"
      "full"
    ]
  ) (cfg.settings.bridge.permissions or { });
in
{
  imports = [
    (common.mkBridge {
      nixosConfig = config;
      name = "telegram";
      description = "Mautrix-Telegram, a Matrix-Telegram hybrid puppeting/relaybot bridge";
      extraPackages = [ pkgs.lottieconverter ];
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
      extraAssertions =
        map (item: {
          assertion = !(lib.hasAttrByPath item.path cfg.settings);
          message = ''
            services.mautrix-telegram.settings.${lib.concatStringsSep "." item.path} is a legacy Python bridge option and is ignored by the Go bridge.
            Migrate it to `services.mautrix-telegram.${item.replacement}`.
            See the NixOS manual section "Migrate from the Python bridge" for migration instructions.
          '';
        }) legacySettings
        ++ [
          {
            assertion = presentLegacyLoggingKeys == [ ];
            message = ''
              services.mautrix-telegram.settings.logging contains legacy Python bridge keys (${lib.concatStringsSep ", " presentLegacyLoggingKeys}).
              The Go bridge uses zeroconfig (`logging.min_level` and `logging.writers`).
              See the NixOS manual section "Migrate from the Python bridge" for migration instructions.
            '';
          }
          {
            assertion = legacyPermissions == { };
            message = ''
              services.mautrix-telegram.settings.bridge.permissions uses legacy Python permission levels (${lib.concatStringsSep ", " (lib.unique (lib.attrValues legacyPermissions))}).
              Replace `"relaybot"` with `"relay"` and `"full"` with `"user"` (or `"puppeting"`).
              See the NixOS manual section "Migrate from the Python bridge" for migration instructions.
            '';
          }
          {
            assertion =
              (cfg.settings.env_config_prefix or null != null)
              || (
                (cfg.settings.network.api_id or cfg.settings.network.app_id or null != null)
                && (cfg.settings.network.api_hash or cfg.settings.network.app_hash or null != null)
              );
            message = ''
              services.mautrix-telegram.settings.network.{api_id,api_hash} must be set (or configure `settings.env_config_prefix` to supply them via environment variables).
              Legacy `MAUTRIX_TELEGRAM_*` environment variables (such as `MAUTRIX_TELEGRAM_TELEGRAM_API_ID` and `MAUTRIX_TELEGRAM_TELEGRAM_API_HASH`) are no longer read automatically by the Go bridge.
              Reference variables from `environmentFiles` in `settings` instead (e.g. `network.api_id = "json::$TELEGRAM_API_ID"` and `network.api_hash = "$TELEGRAM_API_HASH"`).
              See the NixOS manual section "Migrate from the Python bridge" for migration instructions.
            '';
          }
        ];
    })
  ];

  meta = {
    doc = ./telegram.md;
    maintainers = with lib.maintainers; [
      euxane
      vskilet
      eymeric
    ];
  };
}
