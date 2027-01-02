# Mautrix-Telegram {#module-services-mautrix-telegram}

Mautrix-Telegram bridges Matrix and Telegram. For a new installation, create a
private environment file containing `TELEGRAM_API_ID` and `TELEGRAM_API_HASH`,
then configure the bridge:

```nix
{
  services.mautrix-telegram = {
    enable = true;
    environmentFiles = [ "/etc/mautrix/telegram.env" ];
    settings = {
      bridge.permissions."@alice:example.org" = "user";
      network.api_id = "json::$TELEGRAM_API_ID";
      network.api_hash = "$TELEGRAM_API_HASH";
    };
  };
}
```

Use the path provided by your secret manager, or create a root-owned file with
mode `0600`. The module does not create it. Set `settings.homeserver.address`
and `settings.homeserver.domain` if the defaults do not match your homeserver.

## Migrate from the Python bridge {#module-services-mautrix-telegram-migrate}

Go releases starting with 26.10 cannot migrate the Python database. Nixpkgs
provides `pkgs.mautrix-telegram_26_09` specifically for this migration step.

1. Stop the Python bridge and back up its database, configuration, and
   appservice registration.
2. Temporarily set `services.mautrix-telegram.package = pkgs.mautrix-telegram_26_09;`
   (or run `mautrix-telegram` from `pkgs.mautrix-telegram_26_09` directly) against
   the existing database to migrate it.
3. Verify that the intermediate 26.09 release works with the migrated database.
4. Port the migrated settings to NixOS. Use `settings.network` for MTProto
   credentials and `settings.database` for the database connection. Preserve
   the original encryption pickle key if encryption was enabled.
   Note that legacy `MAUTRIX_TELEGRAM_*` environment variables (such as
   `MAUTRIX_TELEGRAM_TELEGRAM_API_ID`, `MAUTRIX_TELEGRAM_TELEGRAM_API_HASH`,
   and `MAUTRIX_TELEGRAM_APPSERVICE_*`) are no longer read automatically,
   except for `MAUTRIX_TELEGRAM_BRIDGE_LOGIN_SHARED_SECRET`. Reference
   variables from `environmentFiles` explicitly in `settings` (`$VAR` /
   `json::$VAR`) or opt into `settings.env_config_prefix`.
5. Archive the old `config.json` securely. The Go module uses `config.yaml`;
   archiving the old configuration does not migrate the database.
6. Remove the `package` override to start the default packaged bridge (26.12)
   with the migrated database.

Existing Telegram and Matrix messages are not erased by migration. In a
multi-user bridge, only one user keeps the original portal for a Telegram group
that is not a supergroup. New portal rooms do not inherit that room's history.
See the [upstream migration notes](https://github.com/mautrix/telegram/releases/tag/v0.2604.0)
for relaybot, group portal, and management room changes.
