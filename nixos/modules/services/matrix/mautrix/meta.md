# Mautrix-Meta {#module-services-mautrix-meta}

Enable the built-in `facebook` or `instagram` instance and grant access to the
Matrix users who will use it:

```nix
{
  services.mautrix-meta.instances.facebook = {
    enable = true;
    environmentFiles = [ "/etc/mautrix/facebook.env" ];
    settings = {
      bridge.permissions."@alice:example.org" = "user";
      encryption.pickle_key = "$PICKLE_KEY";
    };
  };
}
```

Create the environment file yourself or use the path from your secret manager.
For a new instance, generate `PICKLE_KEY` once, for example with `openssl rand
-hex 32`, and back up the key with the database. Keep a separate key per
instance.

When migrating an existing encrypted instance, reuse its exact key. If the
instance used the old module default, that value is `mautrix.bridge.e2ee`.
Changing the configured key does not re-encrypt stored sessions.

See the [upstream bridge documentation](https://docs.mau.fi/bridges/go/meta/index.html)
for account setup and network modes.
