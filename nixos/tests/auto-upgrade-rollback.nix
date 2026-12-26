{ pkgs, ... }:
{
  name = "auto-upgrade-rollback";

  nodes.machine =
    {
      lib,
      pkgs,
      ...
    }:
    {
      nix = {
        enable = true;
        settings = {
          sandbox = false;
          substituters = lib.mkForce [ ];
          hashed-mirrors = null;
          connect-timeout = 1;
        };
      };

      system.switch.enable = true;

      system.activationScripts.failRecovery.text = ''
        if [ -e /run/fail-recovery ]; then
          echo attempted > /run/recovery-seen
          false
        fi
      '';

      # The direct-boot VM has no BIOS embedding area. Exercise GRUB menu
      # regeneration without installing boot code on the root filesystem.
      boot.loader.grub.devices = lib.mkForce [ "nodev" ];
      boot.loader.grub.extraInstallCommands = ''
        echo "$1" >> /run/boot-attempts
        if [ -e /run/fail-boot-once ]; then
          ${pkgs.coreutils}/bin/rm /run/fail-boot-once
          exit 1
        fi
      '';

      environment.etc."upgrade-generation".text = "v1";

      specialisation.target-v2.configuration = {
        environment.etc."upgrade-generation".text = lib.mkForce "v2";
      };

      # Activating this specialisation hangs inside switch-to-configuration
      # (holding the activation lock), unlike a hung health check which
      # only hangs after activation has completed and released the lock.
      specialisation.target-v2-hung.configuration = {
        environment.etc."upgrade-generation".text = lib.mkForce "v2";
        system.activationScripts.hungActivation.text = ''
          trap "" TERM
          echo "$BASHPID" > /run/hung-pid
          printf hung > /run/hung-activation-seen
          ${pkgs.coreutils}/bin/sleep 60
        '';
      };

      system.autoUpgrade = {
        enable = true;
        upgrade = false;
        persistent = false;
        dates = "yearly";
        flags = [
          "--file"
          "/run/upgrade-target.nix"
        ];
        rollback = {
          enable = true;
          timeout = "5s";
          healthCheck = ''
            cat /etc/upgrade-generation > /run/health-check-seen
            mode="$(cat /run/health-check-mode 2>/dev/null || echo pass)"
            case "$mode" in
              pass)
                test "$(cat /etc/upgrade-generation)" = "v2"
                ;;
              fail)
                exit 1
                ;;
              fail-recovery)
                touch /run/fail-recovery
                sleep 60
                ;;
              hang)
                sleep 60
                ;;
              *)
                exit 2
                ;;
            esac
          '';
        };
      };

      system.extraDependencies = [
        pkgs.bash
        pkgs.coreutils
      ];

      # The upgrade service builds the fixture target with nix-build inside
      # the VM, so the store must be writable and the VM needs enough memory
      # for the daemon (mirrors nixos-rebuild-store-path).
      virtualisation = {
        cores = 2;
        memorySize = 4096;
        writableStore = true;
      };
    };

  testScript =
    let
      ln = "${pkgs.coreutils}/bin/ln";
    in
    ''
      from datetime import timedelta

      machine.start()
      machine.wait_for_unit("multi-user.target")

      prev = machine.succeed("readlink -f /run/current-system").strip()
      target = machine.succeed("readlink -f /run/current-system/specialisation/target-v2").strip()
      hung_target = machine.succeed("readlink -f /run/current-system/specialisation/target-v2-hung").strip()
      assert prev != target, f"Expected distinct closures, both were {prev}"
      assert hung_target != prev and hung_target != target, "Expected distinct hung-activation closure"

      # Seed the system profile so we can verify whether upgrades mutate it.
      machine.succeed(f"nix-env -p /nix/var/nix/profiles/system --set {prev}")

      # Point nixos-rebuild build at the given closure via a fast local
      # derivation, and pre-build it so the upgrade service's nix-build is
      # a lookup of a valid output rather than a fresh in-service build.
      def write_upgrade_target(closure):
          machine.succeed(
              f"""cat > /run/upgrade-target.nix <<'EOF'
      {{
        config.system.build.toplevel = derivation {{
          name = "nixos-system-target-v2";
          system = builtins.currentSystem;
          builder = "/bin/sh";
          args = [ "-c" "${ln} -s {closure} $out" ];
          target = builtins.storePath "{closure}";
          ln = builtins.storePath "${ln}";
        }};
      }}
      EOF"""
          )
          machine.succeed("nix-build /run/upgrade-target.nix --attr config.system.build.toplevel --no-out-link")

      write_upgrade_target(target)

      with subtest("Failing healthCheck reverts to previous generation"):
          machine.succeed("rm -f /run/health-check-seen && printf fail > /run/health-check-mode")
          machine.fail("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/health-check-seen").strip() == "v2"
          assert machine.succeed("readlink -f /run/current-system").strip() == prev
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v1"
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == prev
          machine.fail("systemctl is-active nixos-upgrade-rollback.timer")

      with subtest("Hung healthCheck triggers transient rollback timer"):
          machine.succeed("rm -f /run/health-check-seen && printf hang > /run/health-check-mode")
          machine.fail("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/health-check-seen").strip() == "v2"
          assert machine.succeed("readlink -f /run/current-system").strip() == prev
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v1"
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == prev
          machine.fail("systemctl is-active nixos-upgrade-rollback.timer")

      with subtest("Hung activation triggers transient rollback timer"):
          write_upgrade_target(hung_target)
          machine.succeed("rm -f /run/health-check-seen /run/hung-activation-seen && printf pass > /run/health-check-mode")
          machine.fail("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/hung-activation-seen").strip() == "hung"
          machine.fail("test -f /run/health-check-seen")
          machine.fail("kill -0 $(cat /run/hung-pid)")
          assert machine.succeed("readlink -f /run/current-system").strip() == prev
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v1"
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == prev
          machine.fail("systemctl is-active nixos-upgrade-rollback.timer")
          write_upgrade_target(target)

      with subtest("Failed timer rollback releases the upgrade job"):
          machine.succeed("printf fail-recovery > /run/health-check-mode")
          machine.fail("systemctl start nixos-upgrade.service", timeout=timedelta(seconds=30))
          machine.succeed("test -s /run/recovery-seen && rm /run/fail-recovery")
          machine.succeed("systemctl is-failed nixos-upgrade.service")
          machine.succeed(f"{prev}/bin/switch-to-configuration test")

      with subtest("Boot failure restores the previous boot entry and live system"):
          machine.succeed("printf pass > /run/health-check-mode && rm -f /run/boot-attempts && touch /run/fail-boot-once")
          machine.fail("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/boot-attempts").splitlines() == [target, prev]
          assert machine.succeed("readlink -f /run/current-system").strip() == prev
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == prev

      with subtest("Passing healthCheck commits the new generation"):
          machine.succeed("rm -f /run/health-check-seen && printf pass > /run/health-check-mode")
          machine.succeed("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/health-check-seen").strip() == "v2"
          assert machine.succeed("readlink -f /run/current-system").strip() == target
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v2"
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == target
          machine.fail("systemctl is-active nixos-upgrade-rollback.timer")

      with subtest("No-op repairs inconsistent system profile"):
          machine.succeed("rm -f /run/health-check-seen")
          machine.succeed(f"nix-env -p /nix/var/nix/profiles/system --set {prev}")
          machine.succeed("touch /run/fail-boot-once")
          machine.fail("systemctl start nixos-upgrade.service")
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == prev
          machine.succeed("systemctl start nixos-upgrade.service")
          machine.fail("test -f /run/health-check-seen")
          assert machine.succeed("readlink -f /run/current-system").strip() == target
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v2"
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == target

      with subtest("No-op when already running the target generation"):
          machine.succeed("systemctl start nixos-upgrade.service")
          assert machine.succeed("readlink -f /run/current-system").strip() == target
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == target

      with subtest("Profile commit failure reverts live system and recovers"):
          machine.succeed(f"{prev}/bin/switch-to-configuration test")
          machine.succeed(f"nix-env -p /nix/var/nix/profiles/system --set {prev}")
          assert machine.succeed("readlink -f /run/current-system").strip() == prev
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v1"
          # Break the profile path so the commit-time nix-env update fails
          # after activation and the health check have succeeded.
          machine.succeed("rm -rf /nix/var/nix/profiles/system && touch /nix/var/nix/profiles/system")
          machine.succeed("rm -f /run/health-check-seen && printf pass > /run/health-check-mode")
          machine.fail("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/health-check-seen").strip() == "v2"
          assert machine.succeed("readlink -f /run/current-system").strip() == prev
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v1"
          # Repair the fixture and rerun: the upgrade is redone and commits
          # instead of a later run falsely no-op succeeding.
          machine.succeed(f"rm -f /nix/var/nix/profiles/system && nix-env -p /nix/var/nix/profiles/system --set {prev}")
          machine.succeed("rm -f /run/health-check-seen && printf pass > /run/health-check-mode")
          machine.succeed("systemctl start nixos-upgrade.service")
          assert machine.succeed("cat /run/health-check-seen").strip() == "v2"
          assert machine.succeed("readlink -f /run/current-system").strip() == target
          assert machine.succeed("cat /etc/upgrade-generation").strip() == "v2"
          assert machine.succeed("readlink -f /nix/var/nix/profiles/system").strip() == target
          machine.fail("systemctl is-active nixos-upgrade-rollback.timer")
    '';
}
