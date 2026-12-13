# Jellystat {#module-services-jellystat}

[Jellystat](https://github.com/JellyStat/Jellystat) is a free and open source statistics app for Jellyfin and Emby servers.

## Quickstart {#module-services-jellystat-quickstart}

```nix
{
  services.jellystat = {
    enable = true;
    openFirewall = true;
    secretFiles.JWT_KEY = "/run/secrets/jellystat-jwt";
  };
}
```

The JWT key must be at least 32 characters long. Generate one with `openssl rand -base64 48`.

This configuration creates a local PostgreSQL database. Jellystat connects to it over the Unix socket in {file}`/run/postgresql` with peer authentication, so no database password is needed.
The database is named `jellystat` on systems with a {option}`system.stateVersion` of 27.05 or later, and `jellystat_v2` on older systems, so that it never reuses a Jellystat v1 database.

Open `http://<host>:3000` and follow the setup wizard to create the first user and connect a Jellyfin or Emby server.

## Configuration {#module-services-jellystat-configuration}

{option}`services.jellystat.settings` maps directly onto the [environment variables](https://github.com/JellyStat/Jellystat#environment-variables) documented upstream.
The module defines the database variables with types and defaults. Any other variable can be added as a string, integer or boolean:

```nix
{
  services.jellystat.settings = {
    TZ = "Australia/Brisbane";
    REJECT_SELF_SIGNED_CERTIFICATES = false;
  };
}
```

Set the listening address and port with {option}`services.jellystat.listenAddress` and {option}`services.jellystat.port`.
Jellystat must be served from the root of a domain: it cannot be put below a path such as `/jellystat`.

## Secrets {#module-services-jellystat-secrets}

{option}`services.jellystat.secretFiles` maps environment variable names to files.
The module passes each file to the service with systemd `LoadCredential=` and exports its contents at startup, so secrets never enter the Nix store.
This works with secret-management tools such as sops-nix or agenix.

{option}`services.jellystat.secretFiles.JWT_KEY` is required. Add other secrets the same way:

```nix
{
  services.jellystat = {
    settings.JS_GEOLITE_ACCOUNT_ID = "123456";
    secretFiles.JS_GEOLITE_LICENSE_KEY = "/run/secrets/geolite-license-key";
  };
}
```

## External PostgreSQL {#module-services-jellystat-external-database}

```nix
{
  services.jellystat = {
    enable = true;
    database.createLocally = false;

    settings = {
      DB_HOST = "db.example.com";
      DB_USERNAME = "jellystat";
      DB_NAME = "jellystat";
    };

    secretFiles = {
      JWT_KEY = "/run/secrets/jellystat-jwt";
      DB_PASSWORD = "/run/secrets/jellystat-db-password";
    };
  };
}
```

{option}`services.jellystat.secretFiles.DB_PASSWORD` is required when {option}`services.jellystat.database.createLocally` is disabled.

## Directories {#module-services-jellystat-paths}

By default, Jellystat stores its state in {file}`/var/lib/jellystat`, and its backups in {file}`/var/lib/jellystat/backups`.

Change the location with {option}`services.jellystat.dataDir`.
The module creates the directories automatically: through `StateDirectory=` below {file}`/var/lib`, and through systemd-tmpfiles anywhere else.

## Updates {#module-services-jellystat-updates}

The web interface is built from source and installed with the package.
Jellystat's own update checks and its in-app UI updater are turned off: updates come through nixpkgs.

## Migrating from Jellystat v1 {#module-services-jellystat-migrating}

Jellystat v2 is a rewrite and uses a new database. Only the watch history moves over from v1: users, libraries and items are synced again from the media server, and Jellystat accounts, settings and API keys have to be set up again.

1. Before upgrading, open Jellystat v1, go to **Settings → Backup**, create a backup and download it.
2. Rename the v1 options:

   | Jellystat v1                    | Jellystat v2                              |
   | ------------------------------- | ----------------------------------------- |
   | `secretFiles.JWT_SECRET`        | `secretFiles.JWT_KEY` (32+ characters)    |
   | `secretFiles.POSTGRES_PASSWORD` | `secretFiles.DB_PASSWORD`                 |
   | `settings.POSTGRES_IP`          | `settings.DB_HOST`                        |
   | `settings.POSTGRES_PORT`        | `settings.DB_PORT`                        |
   | `settings.POSTGRES_USER`        | `settings.DB_USERNAME`                    |
   | `settings.POSTGRES_DB`          | `settings.DB_NAME`                        |
   | `settings.JS_PORT`              | {option}`services.jellystat.port`          |
   | `settings.JS_LISTEN_IP`         | {option}`services.jellystat.listenAddress` |

   `JS_BASE_URL` and `JS_ENV_DIR` have no replacement.
3. Rebuild. On systems with a {option}`system.stateVersion` older than 27.05, v2 uses a new local database named `jellystat_v2`, and the v1 database `jellystat` is left untouched.
4. Open Jellystat, follow the setup wizard and add the same Jellyfin or Emby server that v1 tracked.
5. Go to **Settings → Backups**, upload the v1 backup and restore it.
6. Once you are happy with the result, the v1 database can be dropped with `sudo -u postgres dropdb jellystat`.

## Troubleshooting {#module-services-jellystat-troubleshooting}

```ShellSession
systemctl status jellystat.service
journalctl -u jellystat.service
```
