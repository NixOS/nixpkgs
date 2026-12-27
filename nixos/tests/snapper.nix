{ ... }:
{
  name = "snapper";

  nodes.machine =
    { pkgs, ... }:
    {
      virtualisation.emptyDiskImages = [
        {
          size = 4096;
          driveConfig.deviceExtraOpts.serial = "aux";
        }
      ];

      virtualisation.fileSystems = {
        "/home" = {
          device = "/dev/disk/by-id/virtio-aux";
          fsType = "btrfs";
          autoFormat = true;
        };
      };
      services.snapper.configs.home.SUBVOLUME = "/home";
      services.snapper.filters = "/nix";
      environment.systemPackages = [ pkgs.acl ];
    };

  nodes.btrfsroot = {
    virtualisation.useDefaultFilesystems = false;
    virtualisation.rootDevice = "/dev/vda";
    virtualisation.fileSystems."/" = {
      device = "/dev/vda";
      fsType = "btrfs";
      autoFormat = true;
    };
    services.snapper.configs.root.SUBVOLUME = "/";
    services.snapper.snapshotRootOnBoot = true;
  };

  testScript = ''
    start_all()

    with subtest("Btrfs home on a non-Btrfs root"):
        machine.wait_for_unit("multi-user.target")
        machine.succeed("btrfs subvolume show /home/.snapshots")
        assert machine.succeed("stat -c %u:%g:%a /home/.snapshots").strip() == "0:0:750"
        machine.fail("systemctl cat snapper-boot.service")
        machine.succeed("snapper -c home list")
        machine.succeed("snapper -c home create --description empty")
        machine.succeed("echo test > /home/file")
        machine.succeed("snapper -c home create --description file")
        machine.succeed("snapper -c home status 1..2")
        machine.succeed("snapper -c home undochange 1..2")
        machine.fail("ls /home/file")
        machine.succeed("snapper -c home delete 2")
        machine.succeed("systemctl --wait start snapper-timeline.service")
        machine.succeed("systemctl --wait start snapper-cleanup.service")

    with subtest("Preserve existing permissions and ACLs"):
        machine.succeed("chgrp users /home/.snapshots")
        machine.succeed("setfacl -m u:nobody:rx,o::x /home/.snapshots")
        acl = machine.succeed("getfacl -p /home/.snapshots")
        machine.succeed("systemctl stop snapperd.service snapper-setup@home.service")
        machine.succeed("snapper -c home list")
        machine.succeed("systemctl is-active snapper-setup@home.service")
        assert machine.succeed("getfacl -p /home/.snapshots") == acl

    with subtest("Report which path is not a Btrfs subvolume"):
        machine.succeed("mkdir /home/plain")
        machine.succeed("btrfs subvolume create /home/nested && mkdir /home/nested/.snapshots")
        for name, path in [("plain", "/home/plain"), ("nested", "/home/nested/.snapshots")]:
            unit = f"snapper-setup@home-{name}.service"
            machine.fail(f"systemctl start {unit}")
            output = machine.succeed(f"journalctl -o cat _SYSTEMD_UNIT={unit}")
            assert path in output, output
            machine.succeed(f"systemctl reset-failed {unit}")

    with subtest("Snapshot a Btrfs root on first boot"):
        btrfsroot.wait_for_unit("multi-user.target")
        btrfsroot.succeed("btrfs subvolume show /.snapshots/1/snapshot")
  '';
}
