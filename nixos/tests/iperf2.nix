{ lib, ... }:
{
  name = "iperf2";
  meta.maintainers = with lib.maintainers; [ randomizedcoder ];

  nodes = {
    server = {
      services.iperf2 = {
        enable = true;
        dualTransport = true;
        enhancedReports = true;
        openFirewall = true;
      };
    };

    lowport = {
      services.iperf2 = {
        enable = true;
        port = 80;
        openFirewall = true;
      };
    };

    bound =
      { config, ... }:
      {
        services.iperf2 = {
          enable = true;
          bind = config.networking.primaryIPAddress;
          openFirewall = true;
        };
      };

    keyed =
      { pkgs, ... }:
      {
        services.iperf2 = {
          enable = true;
          package = pkgs.iperf2.override { enableProfessional = true; };
          dualTransport = true;
          permitKeyFile = "/etc/iperf2/permit-keys.env";
          openFirewall = true;
        };
        # Root-only in /etc, so the DynamicUser can read it only through
        # LoadCredential. The text is still in the Nix store, which is fine
        # for a test; real keys belong in a secret manager.
        environment.etc."iperf2/permit-keys.env" = {
          mode = "0400";
          text = ''
            # comment lines are ignored
            PERMIT_KEY=correct-horse
            PERMIT_KEY_OLD=battery-staple
          '';
        };
      };

    client =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.iperf2 ];
      };
  };

  testScript =
    { nodes, ... }:
    let
      iperf2Pro = lib.getExe nodes.keyed.services.iperf2.package;
      serverIPv6 = nodes.server.networking.primaryIPv6Address;
    in
    ''
      import re

      start_all()

      def udp_received(args, iperf2="iperf2"):
          # Datagrams counted by the server, 0 if it sent no report.
          out = client.succeed(f"{iperf2} -u -t 2 {args} 2>&1")
          report = re.search(r"Server Report:.*?(\d+)/\s*(\d+) \(", out, re.S)
          return int(report[2]) - int(report[1]) if report else 0

      with subtest("TCP, UDP on the adjacent port, and IPv6"):
          server.wait_for_unit("iperf2.service")
          server.wait_for_open_port(5001)
          client.wait_for_unit("multi-user.target")
          # Match in Python, not with `| grep`, so a failing iperf2 fails the test.
          assert "bits/sec" in client.succeed("iperf2 -c server -t 2")
          assert udp_received("-c server -p 5002") > 10
          assert "bits/sec" in client.succeed("iperf2 -c ${serverIPv6} -V -t 2")

      with subtest("a port below 1024"):
          lowport.wait_for_unit("iperf2.service")
          lowport.wait_for_open_port(80)
          assert "bits/sec" in client.succeed("iperf2 -c lowport -p 80 -t 2")

      with subtest("binding to an IPv4 address"):
          bound.wait_for_unit("iperf2.service")
          bound.wait_for_open_port(5001, "${nodes.bound.networking.primaryIPAddress}")
          assert "bits/sec" in client.succeed("iperf2 -c bound -t 2")

      def accepted(args):
          # A rejected client still exits 0; the server resets the connection
          # and the client reports a failed write.
          out = client.succeed(f"iperf2 -c keyed -t 1 {args} 2>&1")
          return "bits/sec" in out and "failed" not in out

      with subtest("permit keys are enforced"):
          keyed.wait_for_unit("iperf2.service")
          keyed.wait_for_open_port(5001)
          assert not accepted("--permit-key=wrong")
          assert not accepted("")
          assert "permit key fail" in keyed.succeed("journalctl -u iperf2")
          l4s = "-c keyed -p 5002 --udp-l4s"
          assert udp_received(l4s, "${iperf2Pro}") == 0
          assert udp_received(f"{l4s} --permit-key=wrong", "${iperf2Pro}") == 0
          assert udp_received(f"{l4s} --permit-key=correct-horse", "${iperf2Pro}") > 10
          # iperf2 stops listening when the key lifetime ends, 20 seconds by
          # default. The module sets --permit-key-timeout=0, so the keys must
          # still work after that.
          started = int(keyed.succeed("systemctl show iperf2 -P ActiveEnterTimestampMonotonic"))
          deadline = started // 1_000_000 + 20
          keyed.wait_until_succeeds(f"read -r up _ < /proc/uptime && (( ''${{up%.*}} > {deadline} ))")
          assert accepted("--permit-key=correct-horse")
          assert accepted("--permit-key=battery-staple")

      with subtest("keys rotate on reload"):
          keyed.succeed(
              "echo PERMIT_KEY=rotated > /etc/iperf2/permit-keys.env",
              "systemctl reload iperf2",
          )
          # The very first client after the reload must see the new keys.
          assert accepted("--permit-key=rotated")
          assert not accepted("--permit-key=correct-horse")
          assert "Loaded 1 permit key" in keyed.succeed("journalctl -u iperf2")
    '';
}
