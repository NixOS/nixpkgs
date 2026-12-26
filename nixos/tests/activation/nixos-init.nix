{ lib, pkgs, ... }:

{
  name = "nixos-init";

  meta.maintainers = with lib.maintainers; [ nikstur ];

  nodes.machine =
    { modulesPath, ... }:
    {
      system.etc.overlay.enable = true;
      services.userborn.enable = true;
      boot.postBootCommands = lib.mkForce "";

      system.nixos-init.enable = true;
      # Forcibly set this to only these specific values.
      boot.nixStoreMountOpts = lib.mkForce [
        "nodev"
        "nosuid"
      ];
    };

  testScript =
    { nodes, ... }:
    let
      activate = "${nodes.machine.system.nixos-init.package}/bin/activate";
    in
    # python
    ''
      with subtest("init"):
        with subtest("/nix/store is mounted with the correct options"):
          findmnt_output = machine.succeed("findmnt --direction backward --first-only --noheadings --output OPTIONS /nix/store").strip()
          print(findmnt_output)
          t.assertIn("nodev", findmnt_output)
          t.assertIn("nosuid", findmnt_output)

        t.assertEqual("${nodes.machine.system.build.toplevel}", machine.succeed("readlink /run/booted-system").strip())

      with subtest("activation"):
        t.assertEqual("${nodes.machine.system.build.toplevel}", machine.succeed("readlink /run/current-system").strip())

        # Verify journal priority prefixes are emitted (and parsed) when stderr
        # is the journal: the message should be at info level (6) and the
        # message text should not contain a literal "<6>".
        machine.succeed("journalctl -b -p info..info -o cat | grep -F 'Setting up /run/current-system'")
        machine.fail("journalctl -b -o cat | grep -F '<6>Setting up'")
        t.assertEqual("${nodes.machine.hardware.firmware}/lib/firmware", machine.succeed("cat /sys/module/firmware_class/parameters/path").strip())
        t.assertEqual("${pkgs.kmod}/bin/modprobe", machine.succeed("cat /proc/sys/kernel/modprobe").strip())
        t.assertEqual("${nodes.machine.environment.usrbinenv}", machine.succeed("readlink /usr/bin/env").strip())
        t.assertEqual("${nodes.machine.environment.binsh}", machine.succeed("readlink /bin/sh").strip())

      machine.wait_for_unit("multi-user.target")

      with subtest("a read-only modprobe path doesn't prevent setting up /usr/bin/env"):
        machine.succeed("rm /usr/bin/env")
        machine.succeed(
          "unshare --mount sh -c '"
          "mount --bind -o ro /proc/sys/kernel/modprobe /proc/sys/kernel/modprobe && "
          "exec ${activate} ${nodes.machine.system.build.toplevel}'"
        )
        t.assertEqual("${nodes.machine.environment.usrbinenv}", machine.succeed("readlink /usr/bin/env").strip())

      with subtest("removing /usr/bin/env and /bin/sh tolerates a read-only root"):
        machine.succeed("mkdir /root/toplevel")
        machine.succeed(
          """echo '{"org.nixos.nixos-init.v1": {"nix_store_mount_opts": [], "env_binary": "", "sh_binary": ""}}' > /root/toplevel/boot.json"""
        )
        machine.succeed(
          "unshare --mount sh -c '"
          "mount -o remount,bind,ro / && mount -t tmpfs tmpfs /run && "
          "exec ${activate} /root/toplevel'"
        )

      with subtest("systemd state passing"):
        systemd_analyze_output = machine.succeed("systemd-analyze")
        print(systemd_analyze_output)
        t.assertIn("(initrd)", systemd_analyze_output, "systemd-analyze has no information about the initrd")

        ps_output = machine.succeed("ps ax -o command | grep systemd | head -n 1")
        print(ps_output)
        t.assertIn("--deserialize", ps_output, "--deserialize flag wasn't passed to systemd")
    '';
}
