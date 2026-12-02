{
  name = "swraid-stage2";

  nodes.machine =
    { lib, pkgs, ... }:
    {
      virtualisation = {
        emptyDiskImages = [
          256
          256
        ];

        # Keep the root disk on virtio and attach the data disks through SCSI.
        # Separate drivers let us hide RAID arrays from initrd.
        qemu.drives = lib.mkForce [
          {
            file = ''"$NIX_DISK_IMAGE"'';
            driveExtraOpts.cache = "writeback";
            driveExtraOpts.werror = "report";
            deviceExtraOpts.serial = "root";
          }
        ];
        qemu.options = [
          "-device lsi53c895a,id=raid"
          "-drive if=none,file=empty0.qcow2,id=raid0,format=qcow2"
          "-device scsi-hd,drive=raid0,bus=raid.0,scsi-id=0"
          "-drive if=none,file=empty1.qcow2,id=raid1,format=qcow2"
          "-device scsi-hd,drive=raid1,bus=raid.0,scsi-id=1"
        ];
      };

      boot.swraid = {
        enable = true;
        mdadmConf = "MAILADDR test@example.com";
      };

      environment.systemPackages = [ pkgs.e2fsprogs ];

      # Discover the data disks only after switching to stage 2.
      boot.initrd.availableKernelModules.sym53c8xx = lib.mkForce false;
    };

  testScript = ''
    from datetime import timedelta

    machine.start()
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_file("/dev/sda")
    machine.wait_for_file("/dev/sdb")

    machine.succeed(
        "mdadm --create /dev/md/stage2 --metadata=1.2 --level=1 "
        "--raid-devices=2 --name=stage2 --homehost=machine --run /dev/sda /dev/sdb"
    )
    machine.wait_until_succeeds("! grep -Eq 'resync|recovery' /proc/mdstat")
    machine.succeed("mkfs.ext4 /dev/md/stage2")
    machine.succeed("mkdir /data && mount /dev/md/stage2 /data")
    machine.succeed("echo preserved > /data/payload")
    machine.succeed("umount /data")

    with subtest("udev assembles the data array after reboot"):
        machine.shutdown()
        machine.start()
        machine.wait_for_unit("multi-user.target")
        machine.wait_until_succeeds("test -b /dev/md/stage2", timeout=timedelta(seconds=30))
        machine.succeed("mount /dev/md/stage2 /data")
        assert machine.succeed("cat /data/payload").strip() == "preserved"
  '';
}
