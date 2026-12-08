# Antigravity Hub {#module-services-antigravity-hub}

[Antigravity](https://antigravity.google) Hub is a web-based interface for
managing autonomous coding agents. This module runs the headless hub server
provided by `pkgs.antigravity-cli` (`agy --hub`).

## Basic Usage {#module-services-antigravity-hub-basic-usage}

Enable the service in your NixOS configuration:

```nix
{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  services.antigravity-hub = {
    enable = true;
    extraPackages = with pkgs; [
      git
      ripgrep
    ];
  };
}
```

By default, the service listens on `127.0.0.1:5387` and runs under a dedicated
`antigravity-hub` system user with state stored in `/var/lib/antigravity-hub`.
It generates a random `ANTIGRAVITY_SERVER_CSRF_TOKEN` on startup so you can
open `http://localhost:5387/` directly in your browser without looking up a
token in the logs.

::: {.warning}
Because `ANTIGRAVITY_SERVER_CSRF_TOKEN` is injected into `GET /`, any local
user on the machine (or anyone who can reach the service through an
unauthenticated reverse proxy) can access the hub and run commands as
{option}`services.antigravity-hub.user`. Do not configure the service to run as
a privileged or personal user on untrusted multi-user machines, and always
require authentication on any reverse proxy in front of it.
:::

## Authentication and User Account {#module-services-antigravity-hub-auth}

To run under a specific user:

```nix
{
  services.antigravity-hub = {
    enable = true;
    user = "alice";
    workingDirectory = "/home/alice/projects";
  };
}
```

Alternatively, when running under the default `antigravity-hub` system user,
supply API keys or gateway credentials via
{option}`services.antigravity-hub.environmentFile` rather than
{option}`services.antigravity-hub.environment` so secrets are not written to
the world-readable Nix store.

::: {.note}
Antigravity Hub binds to `127.0.0.1` only. To access it remotely, place a local
reverse proxy (such as nginx or Caddy) or private mesh tunnel (such as
Tailscale Serve) in front of it.
:::

## Hardening {#module-services-antigravity-hub-hardening}

The service sets `NoNewPrivileges = true` by default, which prevents child
processes from using setuid wrappers in `/run/wrappers/bin` (such as `sudo` or
`newuidmap`). If your workflow requires setuid wrappers, override it in your
configuration:

```nix
{ lib, ... }:

{
  systemd.services.antigravity-hub.serviceConfig.NoNewPrivileges = lib.mkForce false;
}
```
