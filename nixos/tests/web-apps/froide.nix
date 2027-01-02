{
  lib,
  pkgs,
  ...
}:

{
  name = "froide";

  meta.maintainers = with lib.maintainers; [ onny ];

  nodes.machine = {
    virtualisation.memorySize = 4096;

    environment.etc."froide-secret".text = "froide-test-secret-key";

    services.froide = {
      enable = true;
      hostName = "localhost";
      secretKeyFile = "/etc/froide-secret";
      extraApps = [ pkgs.froide-animal ];
      settings.SITE_NAME = "Froide Animal";
    };
  };

  testScript = ''
    start_all()
    machine.wait_for_unit("froide.service", timeout=300)
    machine.wait_for_open_port(8000)

    with subtest("Homepage loads"):
        machine.succeed("curl -fsS http://127.0.0.1:8000/ | grep -q 'animal.js'")

    with subtest("Demo data can be seeded and served by the API"):
        machine.succeed("runuser -u froide -- froide-manage seed_demo")
        machine.succeed(
            "curl -fsS 'http://127.0.0.1:8000/api/v1/venue/?lat=48.714&lng=8.74&radius=5000' | grep -q 'Hof Dicke'"
        )
  '';
}
