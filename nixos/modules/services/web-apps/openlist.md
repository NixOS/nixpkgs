# OpenList {#module-services-openlist}

[OpenList](https://github.com/OpenListTeam/OpenList) is a file list program
that supports multiple storage providers, forked from Alist.

## Quickstart {#module-services-openlist-quickstart}

Start a minimal local instance on `http://[::1]:5244`:

```nix
{
  services.openlist = {
    enable = true;
  };
}
```

On first start, open `http://[::1]:5244` in a browser and complete the web
setup wizard to create the initial administrator account.

## Configuration {#module-services-openlist-configuration}

Configure OpenList through {option}`services.openlist.settings`. The module
writes these settings to `config.json` in the state directory. See the
[upstream configuration documentation](https://doc.oplist.org/configuration/configuration)
for all available options. The module removes null values and passes undeclared
options through.

The state directory defaults to `/var/lib/openlist`. Set
{option}`services.openlist.stateDir` to an absolute path outside the Nix store
to use a different directory. The module creates a custom state directory with
mode `0700`.

Listen on all interfaces with a fixed JWT secret:

```nix
{
  services.openlist = {
    enable = true;
    settings = {
      scheme.address = "0.0.0.0";
      jwt_secret._secret = "/run/secrets/openlist-jwt";
    };
  };
}
```

### Secrets {#module-services-openlist-secrets}

Set options containing secret data to an attribute set with the `_secret`
attribute. The attribute points to a file that contains the value. The module
loads the file through systemd credentials at service start and replaces the
option with its content, so the secret never enters the Nix store. Own the file
as `root` with mode `0400`:

```nix
{
  services.openlist.settings.database.password._secret = "/run/secrets/openlist-db-password";
}
```

### Persistent settings {#module-services-openlist-mutable-config}

By default, {option}`services.openlist.mutableConfig` is `true`, so OpenList
keeps settings changed through the web interface. On each start, the module
merges the declarative configuration into the existing `config.json`, with
declarative values taking precedence. The module always writes the defaults it
declares, such as the listen address, ports, database file, and temporary
directory. Options that the module does not declare and you do not set remain
unchanged. Set `mutableConfig` to `false` to manage the configuration entirely
declaratively.

### Database {#module-services-openlist-database}

OpenList uses SQLite by default. Use MySQL or PostgreSQL instead:

```nix
{
  services.openlist.settings.database = {
    type = "postgres";
    host = "/run/postgresql";
    port = 5432;
    user = "openlist";
    password._secret = "/run/secrets/openlist-db-password";
    name = "openlist";
  };
}
```

Set a custom DSN with {option}`services.openlist.settings.database.dsn`,
which overrides the other connection options. Read the DSN from a secret file
with:

```nix
{
  services.openlist.settings.database.dsn._secret = "/run/secrets/openlist-dsn";
}
```

### TLS {#module-services-openlist-tls}

Enable HTTPS by providing a certificate and key. The module passes both files
to the service through systemd credentials. The certificate may be a Nix store
path because it is public; the private key must remain outside the Nix store:

```nix
{
  services.openlist.settings.scheme = {
    https_port = 443;
    cert_file = "/var/lib/acme/example.org/fullchain.pem";
    key_file = "/var/lib/acme/example.org/key.pem";
  };
}
```

### Extra packages {#module-services-openlist-extra-packages}

Add packages to the service's `PATH` with
{option}`services.openlist.extraPackages`. To enable video thumbnail
generation, add `pkgs.ffmpeg-headless`:

```nix
{
  services.openlist.extraPackages = with pkgs; [
    ffmpeg-headless
  ];
}
```

### Extra flags {#module-services-openlist-extra-flags}

Pass extra command-line flags to the server with
{option}`services.openlist.extraFlags`:

```nix
{
  services.openlist.extraFlags = [
    "--dev"
    "--no-prefix"
  ];
}
```
