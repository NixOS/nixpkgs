{ lib, pkgs, ... }:
let
  settings = {
    devices = {
      samplerate = 48000;
      chunksize = 1024;
      capture = {
        type = "Alsa";
        device = "null";
        channels = 2;
        format = "S16_LE";
      };
      playback = {
        type = "Alsa";
        device = "null";
        channels = 2;
        format = "S16_LE";
      };
    };
    filters = { };
    mixers = { };
    pipeline = [ ];
  };

  immutableConfig = (pkgs.formats.yaml { }).generate "camilladsp.yml" settings;
  configFileConfig = (pkgs.formats.yaml { }).generate "camilladsp-extra.yml" settings;
in
{
  name = "camilladsp";

  meta.maintainers = with lib.maintainers; [ brainrape ];

  nodes.machine =
    { ... }:
    {
      services.camilladsp = {
        enable = true;
        inherit settings;
      };

      specialisation.mutable.configuration = {
        services.camilladsp.settings = lib.mkForce { };
        services.camilladsp.mutableConfig = {
          path = "/var/lib/camilladsp/config.yml";
          initial = settings;
        };
      };

      specialisation.wait.configuration = {
        services.camilladsp.settings = lib.mkForce { };
        services.camilladsp.wait = true;
        services.camilladsp.port = 5005;
      };

      specialisation.configFile.configuration = {
        services.camilladsp.settings = lib.mkForce { };
        services.camilladsp.configFile = configFileConfig;
      };
    };

  testScript =
    { nodes, ... }:
    let
      specialisations = "${nodes.machine.system.build.toplevel}/specialisation";
      switchTo = name: "${specialisations}/${name}/bin/switch-to-configuration test";
    in
    ''
      start_all()
      machine.wait_for_unit("camilladsp.service")

      def cmdline():
          pid = machine.succeed(
              "systemctl show -p MainPID --value camilladsp.service"
          ).strip()
          return machine.succeed(f"tr '\\0' '\\n' < /proc/{pid}/cmdline").splitlines()

      with subtest("immutable settings mode"):
          assert "${immutableConfig}" in cmdline()
          assert machine.succeed("getent passwd camilladsp")
          assert machine.succeed("getent group camilladsp")
          machine.succeed("id camilladsp | grep -qw audio")

      with subtest("switching to mutable mode seeds a writable file"):
          machine.succeed("${switchTo "mutable"}")
          machine.wait_for_unit("camilladsp.service")
          assert "/var/lib/camilladsp/config.yml" in cmdline()
          assert "${immutableConfig}" not in cmdline()
          machine.succeed("grep -q samplerate /var/lib/camilladsp/config.yml")
          machine.succeed("grep -q 48000 /var/lib/camilladsp/config.yml")
          machine.succeed("stat -c %U /var/lib/camilladsp/config.yml | grep -qx camilladsp")
          machine.succeed('printf "\\n# modified\\n" >> /var/lib/camilladsp/config.yml')

      with subtest("switching to wait mode drops the config file"):
          machine.succeed("${switchTo "wait"}")
          machine.wait_for_unit("camilladsp.service")
          machine.wait_for_open_port(5005)
          assert "--wait" in cmdline()
          assert "/var/lib/camilladsp/config.yml" not in cmdline()

      with subtest("switching back to mutable keeps runtime edits"):
          machine.succeed("${switchTo "mutable"}")
          machine.wait_for_unit("camilladsp.service")
          assert "/var/lib/camilladsp/config.yml" in cmdline()
          machine.succeed("grep -q '# modified' /var/lib/camilladsp/config.yml")

      with subtest("switching to an immutable config file"):
          machine.succeed("${switchTo "configFile"}")
          machine.wait_for_unit("camilladsp.service")
          assert "${configFileConfig}" in cmdline()
          assert "/var/lib/camilladsp/config.yml" not in cmdline()
          machine.succeed("grep -q '# modified' /var/lib/camilladsp/config.yml")

      with subtest("switching back to generated settings"):
          machine.succeed("${nodes.machine.system.build.toplevel}/bin/switch-to-configuration test")
          machine.wait_for_unit("camilladsp.service")
          assert "${immutableConfig}" in cmdline()
    '';
}
