{ pkgs, ... }:

{
  name = "tuned";
  meta = { inherit (pkgs.tuned.meta) maintainers; };

  nodes.machine = {
    imports = [ ./common/x11.nix ];

    services.tuned = {
      enable = true;

      profiles = {
        test-profile = {
          sysctls = {
            type = "sysctl";
            replace = true;

            "net.core.rmem_default" = 262144;
            "net.core.wmem_default" = 262144;
          };
        };
      };
    };

    specialisation.changed-config.configuration = {
      services.tuned = {
        settings.dynamic_tuning = true;
        # Setting `profiles` replaces the whole default mapping
        ppdSettings.profiles = {
          power-saver = "laptop-battery-powersave";
          balanced = "balanced";
          performance = "throughput-performance";
        };
      };
    };
  };

  enableOCR = true;

  testScript = ''
    with subtest("Wait for service startup"):
      machine.wait_for_x()
      machine.wait_for_unit("tuned.service")
      machine.wait_for_unit("tuned-ppd.service")

    with subtest("Get service status"):
      machine.succeed("systemctl status tuned.service")

    with subtest("Switch restarts services when their configuration changes"):
      def invocation(unit):
        return machine.succeed(f"systemctl show -P InvocationID {unit}").strip()

      tuned_before = invocation("tuned.service")
      ppd_before = invocation("tuned-ppd.service")

      machine.succeed("/run/booted-system/specialisation/changed-config/bin/switch-to-configuration test >&2")
      machine.wait_for_unit("tuned.service")
      machine.wait_for_unit("tuned-ppd.service")

      machine.succeed("grep -qx 'dynamic_tuning=true' /etc/tuned/tuned-main.conf")
      machine.succeed("grep -qx 'power-saver=laptop-battery-powersave' /etc/tuned/ppd.conf")

      tuned_restarted = invocation("tuned.service") != tuned_before
      ppd_restarted = invocation("tuned-ppd.service") != ppd_before
      print(f"tuned.service restarted: {tuned_restarted}")
      print(f"tuned-ppd.service restarted: {ppd_restarted}")
      assert tuned_restarted, "tuned.service was not restarted"
      assert ppd_restarted, "tuned-ppd.service was not restarted"

    # NOTE(@getchoo): `pkgs.tuned` provides its own `tuned.conf` for tmpfiles.d
    # A naming conflict with it and a `systemd.tmpfiles.settings` entry appeared in the initial PR for this module
    # This breaks the GUI in some cases, and it was annoying to figure out. Make sure it doesn't happen again!
    with subtest("Ensure systemd-tmpfiles paths are configured"):
      machine.succeed("systemd-tmpfiles --cat-config | grep '/etc/tuned/profiles'")
      machine.succeed("systemd-tmpfiles --cat-config | grep '/run/tuned'")

    with subtest("Test GUI"):
      machine.execute("tuned-gui >&2 &")
      machine.wait_for_window("tuned")
      machine.wait_for_text("Start TuneD Daemon")
      machine.screenshot("gui")
  '';
}
