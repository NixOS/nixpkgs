{ lib, pkgs, ... }:

let
  mediaMinPort = 40000;
  mediaMaxPort = 40009;
  mediaPorts = lib.range mediaMinPort mediaMaxPort;

  testTls =
    pkgs.runCommand "edumeet-test-tls"
      {
        nativeBuildInputs = [ pkgs.openssl ];
      }
      ''
        mkdir -p "$out"
        openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
          -keyout "$out/key.pem" \
          -out "$out/cert.pem" \
          -subj "/CN=server" \
          -addext "subjectAltName=DNS:server,DNS:localhost,IP:127.0.0.1"
      '';
in
{
  name = "edumeet";

  nodes = {
    server =
      { pkgs, ... }:
      {
        services.edumeet = {
          enable = true;
          hostName = "server";
          managementServer.enable = true;
        };

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        services.nginx.virtualHosts.server = {
          addSSL = true;
          sslCertificate = "${testTls}/cert.pem";
          sslCertificateKey = "${testTls}/key.pem";
        };
      };

    client = {
      environment.systemPackages = [ pkgs.nodejs ];
    };
  };

  testScript = ''
    start_all()

    server.wait_for_unit("edumeet-setup.service")
    server.wait_for_unit("postgresql.service")
    server.wait_for_unit("edumeet-media-node.service")
    server.wait_for_unit("edumeet-management-server.service")
    server.wait_for_unit("edumeet-room-server.service")
    server.wait_for_unit("nginx.service")

    server.wait_for_open_port(3000)
    server.wait_for_open_port(3030)
    server.wait_for_open_port(8443)
    server.wait_for_open_port(443)

    client.wait_for_unit("network.target")

    # Verify client UI HTML and dynamically generated config.js
    index_html = client.succeed("curl -fsSk https://server/")
    assert "edumeet" in index_html.lower()

    client_config = client.succeed("curl -fsSk https://server/config/config.js")
    assert '"loginEnabled":true' in client_config
    assert (
        '"managementUrl":"https://server/mgmt"' in client_config
        or '"managementUrl":"https://localhost:8443/mgmt"' in client_config
    )

    # Verify full room-server Socket.IO connect + roomReady notification through nginx
    # (exercises room-server -> management-server auth and media-node router setup)
    room_ready = client.succeed(
        "NODE_TLS_REJECT_UNAUTHORIZED=0 node -e '"
        "const ws = new WebSocket(\"wss://server/socket.io/?EIO=4&transport=websocket&peerId=testpeer&roomId=testroom&tenantFqdn=server&reconnectKey=testkey\");"
        "ws.onmessage = (e) => {"
        "  const msg = String(e.data);"
        "  if (msg.startsWith(\"0\")) ws.send(\"40\");"
        "  if (msg.includes(\"roomReady\")) { console.log(msg); ws.close(); process.exit(0); }"
        "};"
        "ws.onclose = (e) => { if (e.code !== 1000) process.exit(1); };"
        "ws.onerror = (e) => { console.error(e); process.exit(1); };"
        "setTimeout(() => process.exit(1), 15000);"
        "'"
    )
    assert "roomReady" in room_ready

    # Verify management server Feathers API/static endpoint through nginx
    mgmt_status = client.succeed(
        "curl -sSk -o /dev/null -w '%{http_code}' https://server/mgmt/tenants"
    ).strip()
    assert mgmt_status in ("200", "401", "403"), f"unexpected /mgmt/tenants status: {mgmt_status}"

    # Verify PostgreSQL migrations ran cleanly
    server.succeed(
        "su - postgres -c \"psql -d edumeet -tAc 'SELECT count(*) FROM knex_migrations'\" | grep -qE '^[1-9][0-9]*$'"
    )
  '';

  # Debug interactively with:
  # - nix-build -A nixosTests.edumeet.driverInteractive
  # - ./result/bin/nixos-test-driver
  # - start_all() # or run_tests()
  # Then open https://localhost:8443 in a browser on the host.
  interactive.sshBackdoor.enable = true;

  interactive.nodes.server = {
    services.nginx.virtualHosts.server.serverAliases = [ "localhost" ];

    services.edumeet = {
      openFirewall = true;
      client.settings = {
        productionPort = 8443;
        managementUrl = "https://localhost:8443/mgmt";
      };
      managementServer.settings.origins = lib.mkForce [
        "https://server"
        "https://localhost:8443"
      ];
      mediaNode = {
        ip = "0.0.0.0";
        announcedIp = "127.0.0.1";
        rtcMinPort = mediaMinPort;
        rtcMaxPort = mediaMaxPort;
      };
    };

    virtualisation.forwardPorts = [
      {
        from = "host";
        host.port = 8443;
        guest.port = 443;
      }
      {
        from = "host";
        host.port = 8080;
        guest.port = 80;
      }
    ]
    ++ lib.concatMap (p: [
      {
        from = "host";
        proto = "udp";
        host.port = p;
        guest.port = p;
      }
      {
        from = "host";
        proto = "tcp";
        host.port = p;
        guest.port = p;
      }
    ]) mediaPorts;
  };
}
