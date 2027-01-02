{ lib, ... }:
{
  name = "qemu-vm-disk-interface";

  meta.maintainers = with lib.maintainers; [ tomfitzhenry ];

  nodes.ahci = {
    virtualisation.qemu.diskInterface = "ahci";
    virtualisation.emptyDiskImages = [ 16 ];
    # Test that qemu-vm adds the AHCI initrd modules itself.
    boot.initrd.includeDefaultModules = false;
  };

  testScript = ''
    ahci.wait_for_unit("multi-user.target")

    with subtest("root disk is attached via AHCI"):
        ahci.succeed("test -b /dev/disk/by-id/ata-QEMU_HARDDISK_root")
        ahci.fail("test -e /dev/disk/by-id/virtio-root")

    with subtest("multiple AHCI disks are attached"):
        ahci.succeed("test -b /dev/sda")
        ahci.succeed("test -b /dev/sdb")
  '';
}
