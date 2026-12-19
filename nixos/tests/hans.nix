{ lib, ... }:
let
  passwordFile = builtins.toFile "hans-passphrase" "secret";
in
{
  name = "hans";
  meta.maintainers = with lib.maintainers; [
    friedrich
    paumr
  ];

  nodes = {
    server = {
      services.hans.server = {
        enable = true;
        network = "10.1.2.0";
        respondToPings = true;
        inherit passwordFile;
      };
      services.nginx = {
        enable = true;
        virtualHosts.default = {
          default = true;
          locations."/".return = "200";
        };
      };
      networking.firewall.allowedTCPPorts = [ 80 ];
    };

    client = {
      services.hans.clients.test = {
        server = "server";
        inherit passwordFile;
      };
    };

    client2 = {
      services.hans.clients.test = {
        server = "server";
        inherit passwordFile;
      };
    };
  };

  testScript = ''
    server.start()
    client.start()
    server.wait_for_unit("hans.service")
    client.wait_for_unit("hans-test.service")

    with subtest("the client gets an address and is reachable through the tunnel"):
        client.wait_until_succeeds("ip -4 addr show | grep -q 'inet 10.1.2.100/'", timeout=60)
        # The server's kernel ignores pings, so the server pings the client.
        server.succeed("ping -c 3 -W 2 10.1.2.100")

    with subtest("the client reaches a web server through the tunnel"):
        server.wait_for_open_port(80)
        client.succeed("curl -sf --max-time 60 http://10.1.2.1/")

    with subtest("Hans answers pings in place of the kernel"):
        server.succeed("test $(sysctl -n net.ipv4.icmp_echo_ignore_all) = 1")
        client.succeed("ping -c 3 -W 2 server")

    with subtest("a second client gets the next address"):
        client2.start()
        client2.wait_until_succeeds("ip -4 addr show | grep -q 'inet 10.1.2.101/'", timeout=60)
        server.succeed("ping -c 3 -W 2 10.1.2.101")
        server.succeed("ping -c 3 -W 2 10.1.2.100")
  '';
}
