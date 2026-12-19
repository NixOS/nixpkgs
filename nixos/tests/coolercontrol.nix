{ lib, pkgs, ... }:
let
  pluginManifest = pkgs.writers.writeTOML "manifest.toml" {
    args = [ "infinity" ];
    executable = lib.getExe' pkgs.coreutils "sleep";
    id = "test";
    type = "integration";
  };
in
{
  name = "coolercontrol";

  nodes = {
    machine = {
      imports = [
        ./common/user-account.nix
        ./common/x11.nix
      ];

      environment.variables.XAUTHORITY = "/home/alice/.Xauthority";
      programs.coolercontrol.enable = true;
      test-support.displayManager.auto.user = "alice";
    };

    plugins = {
      programs.coolercontrol = {
        enable = true;
        gui.enable = false;
        plugins.enable = true;
      };
    };
  };

  testScript = ''
    start_all()

    with subtest("Daemon serves the API and the embedded UI"):
        for node in [machine, plugins]:
            node.wait_for_unit("coolercontrold.service")
            node.wait_for_open_port(11987)
            node.succeed("curl --fail http://localhost:11987/handshake")
            node.succeed("curl --fail --compressed http://localhost:11987/ | grep -i '<html'")

    with subtest("Daemon finds its runtime programs"):
        machine.succeed("journalctl -u coolercontrold.service | grep 'stress-ng found at'")

    with subtest("Desktop app connects to the daemon"):
        machine.wait_for_x()
        machine.execute("su - alice -c 'DISPLAY=:0 systemd-cat coolercontrol' >&2 &")
        machine.wait_for_window("CoolerControl")
        machine.wait_until_succeeds("journalctl | grep 'Successfully connected to the Daemon'", timeout=60)

    with subtest("Plugins run as the unprivileged user"):
        plugins.succeed(
            "install -Dm644 ${pluginManifest} /var/lib/coolercontrol/plugins/test/manifest.toml",
            "systemctl restart coolercontrold.service",
        )
        plugins.wait_until_succeeds("systemctl is-active cc-plugin-test.service", timeout=60)
        plugins.succeed("pgrep --uid cc-plugin-user --full 'sleep infinity'")

    with subtest("Desktop app can be left out"):
        machine.succeed("type -P coolercontrol")
        plugins.fail("type -P coolercontrol")

    machine.log(machine.execute("systemd-analyze security coolercontrold.service --no-pager")[1])
  '';

  meta.maintainers = with lib.maintainers; [ codifryed ];
}
