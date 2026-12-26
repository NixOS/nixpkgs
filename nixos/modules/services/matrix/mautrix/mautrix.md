# Shared Mautrix module helper

Each single-service bridge is a regular NixOS module that imports the module
returned by `mkBridge`. This example uses the WhatsApp package with a minimal
set of bridge-specific defaults:

```nix
{
  config,
  lib,
  pkgs,
  ...
}:
let
  common = import ./common.nix { inherit lib pkgs; };
in
{
  imports = [
    (common.mkBridge {
      nixosConfig = config;
      name = "whatsapp";
      description = "Mautrix-WhatsApp bridge";
      defaultSettings = {
        appservice = {
          port = 29318;
          id = "whatsapp";
          bot.username = "whatsappbot";
          username_template = "whatsapp_{{.}}";
        };
        bridge.permissions."example.org" = "user";
      };
      settingsDescription = "Configuration for Mautrix-WhatsApp.";
    })
  ];

  meta.maintainers = [ ];
}
```

`mkBridge` declares `services.mautrix-<name>` and configures its units when
enabled. Keep bridge-specific defaults, package selection, and documentation in
the bridge module. The helper uses the `bridgev2` configuration schema unless
overridden; Discord uses the older schema.

To add an option specific to one bridge, declare it next to `imports` in the
bridge's own module, as with any other NixOS module:

```nix
{
  imports = [
    (common.mkBridge {
      # ...
    })
  ];

  options.services.mautrix-whatsapp.enableFullHistorySync = lib.mkEnableOption "requesting a full history sync from WhatsApp";

  config.services.mautrix-whatsapp.settings.network.history_sync.request_full_sync =
    lib.mkDefault config.services.mautrix-whatsapp.enableFullHistorySync;
}
```

For multiple instances, see `meta.nix`. Use `mkBridgeOptions` to declare
options in each instance submodule, then pass the enabled instances to
`mkBridgesConfig`. Give each instance its own `serviceName` so that its units,
users, and default state directory are distinct.

The registration unit expands environment references in setting values,
generates the appservice registration, and preserves existing tokens unless
configured replacements take precedence. The bridge reads the resulting
runtime configuration. For local Synapse integration, the helper orders
registration before Synapse startup and grants Synapse access through the
registration group rather than the bridge's data group.
