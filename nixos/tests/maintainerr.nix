{ lib, ... }:
let
  port = 8080;
  basePath = "/maintainerr";
  dataDir = "/srv/maintainerr";
in
{
  name = "maintainerr";
  meta.maintainers = with lib.maintainers; [ allen-liaoo ];

  nodes = {
    machine.services.maintainerr.enable = true;

    custom.services.maintainerr = {
      enable = true;
      inherit dataDir;
      openFirewall = true;
      settings = {
        UI_PORT = port;
        BASE_PATH = basePath;
      };
    };
  };

  testScript = ''
    def wait_for_maintainerr(node, url):
      node.wait_for_unit("maintainerr.service")
      node.wait_until_succeeds(f"curl --fail {url}/api/health/ready")

    start_all()

    with subtest("Maintainerr starts with default settings"):
      wait_for_maintainerr(machine, "http://localhost:6246")
      machine.succeed("curl --fail http://localhost:6246/ | grep -q '<div id=\"root\">'")

    with subtest("state is kept in the data directory and owned by the service user"):
      for path in ["", "maintainerr.sqlite", "logs", "ui"]:
        machine.succeed(f"test \"$(stat -c %U:%G /var/lib/maintainerr/{path})\" = maintainerr:maintainerr")

    with subtest("Maintainerr restarts over the UI staged by the previous start"):
      machine.succeed("systemctl restart maintainerr.service")
      wait_for_maintainerr(machine, "http://localhost:6246")

    with subtest("custom port, base path and data directory are applied"):
      wait_for_maintainerr(custom, "http://localhost:${toString port}${basePath}")
      custom.succeed("test -f ${dataDir}/maintainerr.sqlite")
      custom.fail("test -e /var/lib/maintainerr")

    with subtest("openFirewall exposes the web interface"):
      machine.succeed("curl --fail http://custom:${toString port}${basePath}/api/health/ready")
      custom.fail("curl --fail --connect-timeout 5 http://machine:6246/api/health/ready")
  '';
}
