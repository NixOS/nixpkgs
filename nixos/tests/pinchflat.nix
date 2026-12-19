{ ... }:
{
  name = "pinchflat";

  nodes.machine.services.pinchflat = {
    enable = true;
    selfhosted = true;
  };

  testScript = { nodes, ... }: ''
    port = ${toString nodes.machine.services.pinchflat.port}
    machine.wait_for_unit("pinchflat.service")
    machine.wait_for_open_port(port)
    html = machine.succeed(f"curl --fail --location http://localhost:{port}/")
    assert "Pinchflat-ngx" in html
  '';
}
