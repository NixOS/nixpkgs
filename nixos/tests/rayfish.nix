{ lib, pkgs, ... }:
let
  common = {
    virtualisation.vlans = [ 1 ];
    services.rayfish = {
      enable = true;
      openFirewall = true;
    };
    # Allow mDNS multicast discovery and direct mesh traffic between nodes on the VLAN
    networking.firewall.enable = false;
  };

  # Minimal in-memory pkarr HTTP relay (PUT stores a signed packet, GET serves it)
  # so the sandboxed nodes can publish/resolve network and endpoint records offline.
  pkarrRelay = pkgs.writers.writePython3 "pkarr-relay" { } ''
    from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

    store: dict[str, bytes] = {}


    class Handler(BaseHTTPRequestHandler):
        def do_PUT(self):
            length = int(self.headers.get("Content-Length", "0"))
            store[self.path] = self.rfile.read(length)
            self.send_response(200)
            self.send_header("Content-Length", "0")
            self.end_headers()

        def do_GET(self):
            data = store.get(self.path)
            if data is None:
                self.send_response(404)
                self.send_header("Content-Length", "0")
                self.end_headers()
                return
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def log_message(self, format, *args):
            pass


    ThreadingHTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
  '';
in
{
  name = "rayfish";
  meta.maintainers = pkgs.rayfish.meta.maintainers ++ [ lib.maintainers.malix ];

  nodes = {
    server = {
      imports = [ common ];
      users.users.meshtest = {
        isNormalUser = true;
      };
      systemd.services.pkarr-relay = {
        description = "Minimal local pkarr HTTP relay for testing";
        wantedBy = [ "multi-user.target" ];
        serviceConfig.ExecStart = pkarrRelay;
      };
    };

    client = {
      imports = [ common ];
    };
  };

  testScript = ''
    import json
    import re

    start_all()
    server.wait_for_unit("rayfish.service")
    client.wait_for_unit("rayfish.service")
    server.wait_for_unit("pkarr-relay.service")
    server.wait_for_open_port(8080)

    with subtest("CLI is installed and runnable"):
      server.succeed("ray --version")

    with subtest("config directory has root:rayfish 0750 permissions"):
      server.succeed("ray status")
      assert server.succeed("stat -c '%U:%G %a' /etc/rayfish").strip() == "root:rayfish 750"

    with subtest("nodes form a mesh network"):
      server_eth1 = server.succeed("ip -4 -o addr show eth1 | awk '{print $4}' | cut -d/ -f1").strip()
      relay_url = f"http://{server_eth1}:8080/pkarr"
      for node in (server, client):
        node.succeed(f"ray config set discovery-dns {relay_url} --replace")
        node.succeed("systemctl restart rayfish.service")
        node.wait_for_unit("rayfish.service")

      server.succeed("ray create --name test --hostname server")
      invite = server.succeed("ray invite test create --hostname client")
      invite = re.sub(r"\x1b\[[0-9;]*m", "", invite)
      match = re.search(r"ray join ([A-Za-z0-9]{20,})", invite)
      assert match, f"no invite code in output: {invite!r}"

      # Offline VMs have no internet relay or QAD-observed public IP, so seed
      # client's warm endpoint hints with server's VLAN UDP socket(s).
      server_id = json.loads(server.succeed("ray status --json"))["endpoint"]
      server_ports = [
        p
        for p in server.succeed(
          "ss -4 -H -ulnp | awk '/\"ray\"/ {print $4}' | sed 's/.*://' | sort -u"
        ).splitlines()
        if p and p != "5353"
      ]
      assert server_ports, "could not determine ray UDP port on server"
      now = int(server.succeed("date +%s").strip())
      hints = "".join(
        f'\n[[endpoint_hints]]\npeer = "{server_id}"\naddr = {{ Ip = "{server_eth1}:{port}" }}\nlast_success = {now}\n'
        for port in server_ports
      )
      client.succeed(f"cat <<'EOF' >> /etc/rayfish/settings.toml\n{hints}EOF")
      client.succeed("systemctl restart rayfish.service")
      client.wait_for_unit("rayfish.service")

      client.succeed(f"ray join {match.group(1)} --name test --hostname client")

      def get_mesh_ip(node):
        status = json.loads(node.succeed("ray status --json"))
        for net in status.get("networks") or []:
          if net.get("name") == "test" and net.get("my_ipv6"):
            return net["my_ipv6"]
        return None

      def has_peer(node, hostname):
        status = json.loads(node.succeed("ray status --json"))
        return any(
          p.get("hostname") == hostname
          for net in status.get("networks") or []
          for p in net.get("peers") or []
        )

      retry(lambda _: has_peer(server, "client"), timeout_seconds=60)
      server_ip = get_mesh_ip(server)
      assert server_ip, "server has no mesh IPv6"
      client.wait_until_succeeds(f"ping -c 1 -W 2 {server_ip}", timeout=60)

    with subtest("mesh SSH enforces allow/deny policy"):
      ssh_base = "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ConnectTimeout=8 -o PreferredAuthentications=none,publickey"

      # Off by default: port 22 is blocked over the mesh
      _, out = client.execute(f"{ssh_base} root@{server_ip} whoami 2>&1")
      assert re.search(r"timed out|timeout|refused|no route|closed", out, re.I), f"expected blocked SSH while off, got: {out!r}"

      server.succeed("ray firewall ssh on")

      # Open, but unauthorized peer is rejected at auth
      _, out = client.execute(f"{ssh_base} root@{server_ip} whoami 2>&1")
      assert re.search(r"permission denied|authentication fail", out, re.I), f"expected auth denial for unauthorized peer, got: {out!r}"

      # Default allow permits non-root users only
      server.succeed("ray firewall ssh allow test client")
      _, out = client.execute(f"{ssh_base} root@{server_ip} whoami 2>&1")
      assert re.search(r"permission denied|authentication fail", out, re.I), f"expected root denial under default allow, got: {out!r}"

      out = client.succeed(f"{ssh_base} meshtest@{server_ip} whoami").strip()
      assert out == "meshtest", f"expected whoami == 'meshtest', got: {out!r}"

      # Revoke access
      server.succeed("ray firewall ssh deny test client")
      _, out = client.execute(f"{ssh_base} meshtest@{server_ip} whoami 2>&1")
      assert re.search(r"permission denied|authentication fail", out, re.I), f"expected auth denial after deny, got: {out!r}"

    with subtest("daemon stops cleanly with ExecStopPost cleanup"):
      server.succeed("systemctl stop rayfish.service")
      server.succeed("test \"$(systemctl is-failed rayfish.service || true)\" != failed")
  '';
}
