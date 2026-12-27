# Versity S3 Gateway {#module-services-versitygw}

[Versity S3 Gateway](https://github.com/versity/versitygw) exposes a filesystem through an S3-compatible API.
See the [upstream configuration reference](https://github.com/versity/versitygw/wiki/Global-Options) for environment variables supported by [](#opt-services.versitygw.settings).

By default, S3 and the admin API share port 7070 on all interfaces.
Before exposing S3, set `VGW_ADMIN_PORT` to `127.0.0.1:7080` to keep the admin API local.

The default POSIX backend stores S3 metadata in extended attributes.
Preserve them when backing up and restoring files.

## External metadata and version storage {#module-services-versitygw-external-storage}

The service uses `ProtectSystem=strict`.
Add any external metadata or version directories to `systemd.services.versitygw.serviceConfig.ReadWritePaths`.
