{ lib, ... }:
{
  name = "llama-cpp";
  meta.maintainers = with lib.maintainers; [ booxter ];

  nodes.machine = {
    services.llama-cpp.enable = true;
  };

  testScript = ''
    machine.wait_for_unit("llama-cpp.service")
    machine.wait_for_open_port(8080)

    with subtest("serve the web UI"):
        html = machine.succeed("curl --fail --compressed http://localhost:8080/")
        assert "<!doctype html>" in html.lower()
  '';
}
