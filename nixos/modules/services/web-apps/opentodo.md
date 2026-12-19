# OpenTodo {#module-services-opentodo}

[OpenTodo](https://open-todo.app) is a self-hosted, offline-first task manager.

## Configuration {#module-services-opentodo-configuration}

The server listens on `127.0.0.1:8080`. Installing the app, offline use, push
notifications and passkeys need https, so run it behind a reverse proxy and set
`OPENTODO_BASE_URL` to the public address:

```nix
{
  services.opentodo = {
    enable = true;
    settings.OPENTODO_BASE_URL = "https://todo.example.com";
    environmentFile = "/run/secrets/opentodo.env";
  };

  services.caddy = {
    enable = true;
    virtualHosts."todo.example.com".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
    '';
  };
}
```

The proxy must pass the app's files through unchanged, as installed apps check
them against the release's signature. See upstream's
[reverse proxy notes](https://github.com/OpenTodoApp/OpenTodo/blob/main/docs/self-hosting/README.md#3-reverse-proxy-and-tls).

Settings in [](#opt-services.opentodo.settings) end up in the Nix store; put
secrets in [](#opt-services.opentodo.environmentFile).

## Administration {#module-services-opentodo-administration}

`opentodo-manage` runs `opentodo` as the service user with the service's
settings. Run it as root:

```ShellSession
$ sudo opentodo-manage reset-owner-password
```
