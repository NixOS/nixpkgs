{ ... }:
let
  common =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.attr ];

      virtualisation.emptyDiskImages = [ 64 ];
      virtualisation.fileSystems = {
        # Validated in the initrd
        "/".options = [ "x-systemd.validatefs" ];
        # Validated in stage 2
        "/data" = {
          device = "/dev/vdb";
          fsType = "ext4";
          autoFormat = true;
          options = [ "x-systemd.validatefs" ];
        };
      };
    };
in
{
  name = "systemd-validatefs";

  nodes = {
    machine = common;
    initrd_mount_point = common;
    initrd_gpt = common;
  };

  testScript = ''
    def set_constraint(machine, name, value, path):
        machine.succeed(f"setfattr -n user.validatefs.{name} -v '{value}' {path}")

    def reboot(machine):
        machine.succeed("sync")
        machine.shutdown()
        machine.start()

    def passed(path):
        machine.wait_for_unit("multi-user.target")
        machine.succeed(
            f"journalctl -b -t systemd-validatefs --grep \"File system '{path}' passed validation constraints\""
        )

    with subtest("file systems without constraints are accepted"):
        machine.wait_for_unit("multi-user.target")
        for path in ["/sysroot", "/data"]:
            machine.succeed(
                f"journalctl -b -t systemd-validatefs --grep \"File system '{path}' has no validation constraints set\""
            )

    with subtest("file systems with matching constraints are accepted"):
        set_constraint(machine, "mount_point", "/", "/")
        set_constraint(machine, "mount_point", "/data", "/data")
        reboot(machine)
        passed("/sysroot")
        passed("/data")

    # Validation failure triggers FailureAction=reboot-immediate, so each test
    # needs its own machine.

    with subtest("mismatch is rejected in stage 2"):
        set_constraint(machine, "mount_point", "/elsewhere", "/data")
        reboot(machine)
        machine.wait_for_console_text("supposed to be mounted on one of /elsewhere only, but is mounted on /data")
        machine.wait_for_shutdown()

    with subtest("mismatch is rejected in the initrd"):
        initrd_mount_point.wait_for_unit("multi-user.target")
        set_constraint(initrd_mount_point, "mount_point", "/elsewhere", "/")
        reboot(initrd_mount_point)
        initrd_mount_point.wait_for_console_text("supposed to be mounted on one of /elsewhere only, but is mounted on /sysroot")
        initrd_mount_point.wait_for_shutdown()

    # The disk has no partition table, so any GPT constraint has to fail.
    with subtest("GPT constraints are checked in the initrd"):
        initrd_gpt.wait_for_unit("multi-user.target")
        set_constraint(initrd_gpt, "gpt_label", "root", "/")
        reboot(initrd_gpt)
        initrd_gpt.wait_for_console_text("supposed to be on a GPT partition table, but is not")
        initrd_gpt.wait_for_shutdown()
  '';
}
