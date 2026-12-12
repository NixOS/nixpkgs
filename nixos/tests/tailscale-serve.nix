{ lib, pkgs, ... }:

let
  # Reuse the isolated control server and its client TLS configuration.
  headscaleNodes = (import ./headscale.nix { inherit lib pkgs; }).nodes;
in
{
  name = "tailscale-serve";

  nodes = {
    inherit (headscaleNodes) headscale;
    client = {
      imports = [ headscaleNodes.peer1 ];
      services.tailscale = {
        disableUpstreamLogging = true;
        serve = {
          enable = true;
          services.example = {
            # Verify the local Serve configuration without advertising it to the control server.
            advertised = false;
            endpoints."tcp:80" = "http://127.0.0.1:8080";
          };
        };
      };
    };
  };

  testScript = ''
    import json
    import shlex
    from datetime import timedelta

    serve_unit = "tailscale-serve.service"

    def assert_serve_waiting_for_tailscale():
        jobs = client.succeed(f"systemctl list-jobs --before --full --no-legend {serve_unit}")
        t.assertIn("tailscale-online.target/start", jobs)


    headscale.wait_for_unit("headscale.service")
    headscale.wait_for_open_port(443)
    headscale.succeed("headscale users create test")
    auth_key = headscale.succeed("headscale preauthkeys -u 1 create").strip()

    with subtest("Serve waits for Tailscale before login"):
        client.wait_for_unit("tailscaled.service")
        assert_serve_waiting_for_tailscale()

    with subtest("Serve applies its configuration once Tailscale is ready"):
        client.succeed(
            f"tailscale up --login-server=https://headscale --auth-key={shlex.quote(auth_key)}"
        )
        client.wait_for_unit(serve_unit, timeout=timedelta(minutes=1))
        serve_config = json.loads(client.succeed("tailscale serve get-config --all"))
        t.assertEqual(
            serve_config["services"]["svc:example"]["endpoints"],
            {"tcp:80": "http://127.0.0.1:8080"},
        )

    with subtest("A readiness timeout prevents Serve from starting after a daemon restart"):
        client.succeed("tailscale down")
        client.succeed("systemctl restart tailscaled.service")
        assert_serve_waiting_for_tailscale()
        client.wait_until_succeeds(
            f'jobs=$(systemctl list-jobs --no-legend {serve_unit}) && test -z "$jobs"',
            timeout=timedelta(minutes=2),
        )
        t.assertEqual(
            client.get_unit_property("tailscale-wait-online.service", "Result"), "timeout"
        )
        client.require_unit_state(serve_unit, "inactive")
  '';
}
