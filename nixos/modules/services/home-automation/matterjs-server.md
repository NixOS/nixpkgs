# matterjs-server {#module-services-matterjs-server}

[matterjs-server](https://github.com/matter-js/matterjs-server) is a Matter controller with a Home Assistant compatible WebSocket API.

```nix
{ services.matterjs-server.enable = true; }
```

The WebSocket API is then available to local clients at `ws://127.0.0.1:5580/ws`.

## Firewall and sleepy devices {#module-services-matterjs-server-firewall}

Battery-powered (sleepy) devices may stay silent for several minutes to hours between reports.
The firewall only lets these reports through while connection tracking (conntrack) remembers the UDP flow.
Reports outside of the conntrack interval may be dropped, so devices may show outdated values or become unavailable, even though commissioning and controlling them works.

To solve this, open the Matter port.
The server uses a different, ephemeral port on every start by default, so set a fixed port and open it on the interfaces through which your devices are reached:

```nix
{
  services.matterjs-server = {
    enable = true;
    openFirewall = true;
    matterPort = 5540;
    matterInterfaces = [
      "enp11s0"
      "wpan0"
    ];
  };
}
```

Use the LAN interface for Wi-Fi and Ethernet devices, and for Thread devices behind a border router on another host.
Use the Thread interface, usually `wpan0`, for Thread devices behind a border router on the same host.

Alternatively, conntrack timeouts can be increased, see [Stateful firewalls](https://github.com/matter-js/matterjs-server/blob/main/docs/os_requirements.md#stateful-firewalls-host-vm-hypervisor) in the upstream documentation.
