{ lib, ... }: {
  name = "xfstests";
  meta.maintainers = with lib.maintainers; [ alberand ];

  nodes.machine = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.xfstests ];
    # Creates /dev/vdb (TEST_DEV) and /dev/vdc (SCRATCH_DEV)
    virtualisation.emptyDiskImages = [
      1024
      1024
    ];
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")

    # Format the two virtual block devices
    machine.succeed("mkfs.ext4 -F /dev/vdb")
    machine.succeed("mkfs.ext4 -F /dev/vdc")

    # Create mountpoints and run a fast smoke test (e.g. generic/001)
    machine.succeed("mkdir -p /mnt/{test,scratch}")
    machine.succeed(
        "TEST_DEV=/dev/vdb TEST_DIR=/mnt/test "
        "SCRATCH_DEV=/dev/vdc SCRATCH_MNT=/mnt/scratch "
        "RESULT_BASE=/root/results FSTYP=ext4 "
        "xfstests-check generic/001"
    )
  '';
}
