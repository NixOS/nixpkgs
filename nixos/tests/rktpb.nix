{ lib, ... }:

{
  name = "rktpb";
  meta.maintainers = with lib.maintainers; [ JackeyDragon ];

  nodes.machine = {
    services.rktpb.enable = true;
  };

  testScript = ''
    machine.wait_for_unit("rktpb.service")
    machine.wait_for_open_port(6900)

    with subtest("Homepage"):
        machine.succeed("curl -fsS http://127.0.0.1:6900/")

    with subtest("Web interface"):
        machine.succeed("curl -fsS http://127.0.0.1:6900/web")

    with subtest("Create paste"):
        url = machine.succeed(
            "curl -fsS --data-binary 'ma boiiiiiiiii' http://127.0.0.1:6900/"
        ).strip()
        assert url.startswith("http://127.0.0.1:6900/")

    with subtest("Retrieve paste"):
        content = machine.succeed(f"curl -fsS {url}")
        assert content == "ma boiiiiiiiii"

    with subtest("Persistence"):
        machine.succeed("systemctl restart rktpb.service")
        machine.wait_for_unit("rktpb.service")
        machine.wait_for_open_port(6900)
        content = machine.succeed(f"curl -fsS {url}")
        assert content == "ma boiiiiiiiii"

    with subtest("Delete paste"):
        machine.succeed(f"curl -fsS -X DELETE {url}")
        status = machine.succeed(
            f"curl -sS -o /dev/null -w '%{{http_code}}' {url}"
        )
        assert status == "404"
  '';
}
