# Cleanuparr {#module-services-cleanuparr}

[Cleanuparr](https://github.com/Cleanuparr/Cleanuparr) is a download queue cleaner for the *arr ecosystem.

## Basic usage {#module-services-cleanuparr-basic-usage}

```nix
{
  services.cleanuparr = {
    enable = true;
    openFirewall = true;
  };
}
```

This configuration runs Cleanuparr with a SQLite database and serves the web UI on port `11011` on all interfaces. {option}`services.cleanuparr.openFirewall` opens that port in the firewall; it defaults to `false`.

## Storage and service account {#module-services-cleanuparr-storage}

Cleanuparr stores its configuration, SQLite database and ASP.NET Data Protection keyring in `/var/lib/cleanuparr`, and its logs in `/var/log/cleanuparr`. Systemd creates both directories with mode `0750` through `StateDirectory` and `LogsDirectory`.

To use other directories, set {option}`services.cleanuparr.settings.CLEANUPARR_CONFIG_PATH` and {option}`services.cleanuparr.settings.CLEANUPARR_LOGS_PATH`, and create the directories yourself:

```nix
{
  services.cleanuparr.settings.CLEANUPARR_CONFIG_PATH = "/srv/cleanuparr";
  systemd.tmpfiles.rules = [ "d /srv/cleanuparr 0750 cleanuparr cleanuparr - -" ];
}
```

The module creates a system user and group named `cleanuparr`. A custom {option}`services.cleanuparr.user` or {option}`services.cleanuparr.group` must already exist. Use a shared group to give other *arr services access to files that Cleanuparr manages.

## Environment variables {#module-services-cleanuparr-environment}

```nix
{
  services.cleanuparr.settings = {
    BIND_ADDRESS = "127.0.0.1";
    TZ = "Australia/Melbourne";
    DOTNET_GCConserveMemory = 5;
  };
}
```

Each attribute of {option}`services.cleanuparr.settings` becomes an environment variable of the same name, matching the variables in the upstream documentation. Attributes set to `null` are omitted. The module declares and validates common variables, such as `PORT`, `BIND_ADDRESS`, `BASE_PATH` and the database variables, and passes any other attribute through unchecked.

Values in `settings` take precedence over the variables the module sets.

`settings` values end up in the world-readable Nix store. Put secrets in a file and point {option}`services.cleanuparr.environmentFile` at it. Systemd reads that file at runtime, and Nix does not validate its contents.

## Network and reverse proxy {#module-services-cleanuparr-network}

```nix
{
  services.cleanuparr.settings = {
    BIND_ADDRESS = "127.0.0.1";
    BASE_PATH = "/cleanuparr";
  };
}
```

`PORT` sets the TCP port of the web UI and API. `BIND_ADDRESS` accepts a literal IP address, or `0.0.0.0` or `*` for all interfaces.

`BASE_PATH` serves Cleanuparr under a URL prefix behind a reverse proxy. The path starts with `/`, does not end with `/`, and contains only letters, numbers, hyphens and underscores in each segment. Evaluation fails for paths with dots or repeated slashes.

## PostgreSQL {#module-services-cleanuparr-postgresql}

```nix
{
  services.cleanuparr.settings.DATABASE_PROVIDER = "postgres";
}
```

With `DATABASE_PROVIDER = "postgres"`, the module provisions a local PostgreSQL database and role named after `POSTGRES_DB` and `POSTGRES_USER`, and enables `services.postgresql` with `mkDefault`. Cleanuparr connects over the Unix socket in `/run/postgresql` with peer authentication, which needs no password and no extra `pg_hba.conf` entry. Peer authentication requires `POSTGRES_USER` to equal {option}`services.cleanuparr.user`.

To connect to an external PostgreSQL instance, turn off local provisioning and give a host and password file:

```nix
{
  services.cleanuparr = {
    enable = true;
    database = {
      createLocally = false;
      passwordFile = "/run/secrets/cleanuparr-postgres";
    };
    settings = {
      DATABASE_PROVIDER = "postgres";
      POSTGRES_HOST = "db.example.com";
    };
  };
}
```

`POSTGRES_PORT` defaults to Npgsql's default of `5432`. Systemd loads {option}`services.cleanuparr.database.passwordFile` with `LoadCredential`, and the start script exports its contents as `POSTGRES_PASS`, so the password stays out of the Nix store and the unit file.

`POSTGRES_EXTRA_PARAMS` appends [Npgsql connection-string parameters](https://www.npgsql.org/doc/connection-string-parameters.html), such as `SSL Mode=Require`, without validation. Npgsql is the .NET PostgreSQL client library that Cleanuparr uses.

To use peer authentication with a local database that you manage yourself, set `POSTGRES_HOST` to the socket directory and leave {option}`services.cleanuparr.database.passwordFile` unset:

```nix
{
  services.cleanuparr = {
    enable = true;
    database.createLocally = false;
    settings = {
      DATABASE_PROVIDER = "postgres";
      POSTGRES_HOST = "/run/postgresql";
    };
  };
}
```
