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

Stop the Python bridge and back up its database, configuration, and appservice
registration. Run an intermediate Go release, such as
[26.09](https://github.com/mautrix/telegram/releases/tag/v0.2609.0), against the
existing database. Verify the migration before starting the packaged bridge:
Go releases starting with 26.10 cannot migrate the Python database.

Port the migrated settings to NixOS: use `settings.network` for MTProto
credentials and `settings.database` for the database connection. Preserve the
original encryption pickle key if encryption was enabled. Archive the old
`config.json` outside the bridge's data directory after verifying the migration;
the module refuses to start the Go bridge while that file remains. Moving the
file alone does not migrate the database.

Existing Telegram and Matrix messages are not erased by migration. In a
multi-user bridge, only one user keeps the original portal for a Telegram group
that is not a supergroup. New portal rooms do not inherit that room's history.
See the [upstream migration notes](https://github.com/mautrix/telegram/releases/tag/v0.2604.0)
for relaybot, group portal, and management room changes.
