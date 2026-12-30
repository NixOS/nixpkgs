{ runTest }:

let
  # A testScript fragment to prepare the disk image.
  useDiskImage = machine: ''
    import os
    import subprocess
    import tempfile

    tmp_disk_image = tempfile.NamedTemporaryFile()

    subprocess.run([
      "${machine.virtualisation.qemu.package}/bin/qemu-img",
      "create",
      "-f",
      "qcow2",
      "-b",
      "${machine.system.build.image}/${machine.image.filePath}",
      "-F",
      "raw",
      tmp_disk_image.name,
    ])

    # Set NIX_DISK_IMAGE so that the qemu script finds the right disk image.
    os.environ['NIX_DISK_IMAGE'] = tmp_disk_image.name
  '';

  espPartition = {
    # This is simply a "marker" partition. All tests are direct booted via
    # QEMU and not actually from this ESP. We, however, still need this
    # partition so systemd-repart can e.g. write a new root partition into its
    # padding. This is never mounted.
    image.repart.partitions."10-esp" = {
      repartConfig = {
        Type = "esp";
        # Don't use vfat here because vfat fs images on 4KiB blocks need to be
        # at least 260MiB in size. Using ext4 here reduces the footprint of the
        # test.
        Format = "ext4";
        SizeMinBytes = "1M";
        SizeMaxBytes = "1M";
      };
    };
  };

  rootPartition =
    { config, ... }:
    {
      image.repart.partitions."20-root" = {
        repartConfig = {
          Type = "root";
          Format = config.fileSystems."/".fsType;
          Label = "root";
          SizeMinBytes = "4M";
          SizeMaxBytes = "4M";
        };
      };

      virtualisation.fileSystems = {
        "/" = {
          device = "/dev/disk/by-partlabel/root";
          fsType = "ext4";
        };
      };

    };

  common = {
    imports = [ ../modules/image/repart.nix ];

    virtualisation.useDefaultFilesystems = false;

    # systemd-repart operates on disks with a partition table. The qemu module,
    # however, creates separate filesystem images without a partition table, so
    # we have to create a disk image manually.
    image.repart = {
      enable = true;
      name = "image";
    };
  };
in
{
  basic = runTest (
    { lib, ... }: {
      name = "systemd-repart";
      meta.maintainers = with lib.maintainers; [ nikstur ];

      nodes.machine = {
        imports = [
          common
          rootPartition
        ];

        # Add some padding to the root partition so we can increase it
        image.repart.partitions."20-root".repartConfig.PaddingMinBytes = "4M";

        boot.initrd.systemd.repart.enable = true;
        systemd.repart.partitions = {
          "10-root" = {
            Type = "root";
          };
        };
      };

      testScript =
        { nodes, ... }:
        ''
          ${useDiskImage nodes.machine}

          machine.start()
          machine.wait_for_unit("multi-user.target")

          machine.succeed("journalctl --boot --grep 'Growing existing partition 0.' --identifier systemd-repart")
        '';
    }
  );

  encrypt-tpm2 = runTest (
    { lib, ... }: {
      name = "systemd-repart-encrypt-tpm2";
      meta.maintainers = with lib.maintainers; [ flokli ];

      nodes.machine =
        {
          lib,
          ...
        }:
        {
          imports = [
            common
            rootPartition
          ];

          # Add some padding to the root partition to put the new encrypted var partition into.
          image.repart.partitions."20-root".repartConfig.PaddingMinBytes = "64M";

          boot.initrd.luks.devices = lib.mkVMOverride {
            created-crypt = {
              device = "/dev/disk/by-partlabel/created-crypt";
              crypttabExtraOpts = [ "tpm2-device=auto" ];
            };
          };
          boot.initrd.systemd.repart.enable = true;
          systemd.repart.partitions = {
            "10-crypt" = {
              Type = "var";
              Label = "created-crypt";
              Format = "ext4";
              Encrypt = "tpm2";
              TPM2PCRs = "7";
            };
          };
          virtualisation.tpm.enable = true;
          virtualisation.fileSystems = {
            "/var" = {
              device = "/dev/mapper/created-crypt";
              fsType = "ext4";
            };
          };
        };

      testScript =
        { nodes, ... }:
        ''
          ${useDiskImage nodes.machine}

          machine.start()
          machine.wait_for_unit("multi-user.target")

          machine.succeed("journalctl --boot --grep 'Encrypting future partition 1' --identifier systemd-repart")

          assert "/dev/mapper/created-crypt" in machine.succeed("mount")
        '';
    }
  );

  after-initrd = runTest (
    { lib, ... }: {
      name = "systemd-repart-after-initrd";
      meta.maintainers = with lib.maintainers; [ nikstur ];

      nodes.machine = {
        imports = [
          common
          rootPartition
        ];

        # Add some padding to the root partition so we can increase it
        image.repart.partitions."20-root".repartConfig.PaddingMinBytes = "4M";

        systemd.repart.enable = true;
        systemd.repart.partitions = {
          "10-root" = {
            Type = "root";
          };
        };
      };

      testScript =
        { nodes, ... }:
        ''
          ${useDiskImage nodes.machine}

          machine.start()
          machine.wait_for_unit("multi-user.target")

          machine.succeed("journalctl --grep 'Growing existing partition 0.' --identifier systemd-repart")
        '';
    }
  );

  create-root = runTest (
    { lib, ... }: {
      name = "systemd-repart-create-root";
      meta.maintainers = with lib.maintainers; [ nikstur ];

      nodes.machine = {
        imports = [
          common
          espPartition
        ];

        # Add some padding to the esp to put the new root partition into.
        image.repart.partitions."10-esp".repartConfig.PaddingMinBytes = "32M";

        virtualisation.fileSystems = {
          "/" = {
            device = "/dev/disk/by-partlabel/created-root";
            fsType = "ext4";
          };
        };

        boot.initrd.systemd.repart.enable = true;
        boot.initrd.systemd.repart.device = "/dev/vda";
        systemd.repart.partitions = {
          "10-root" = {
            Type = "root";
            Label = "created-root";
            Format = "ext4";
          };
        };
      };

      testScript =
        { nodes, ... }:
        ''
          ${useDiskImage nodes.machine}

          machine.start()
          machine.wait_for_unit("multi-user.target")

          machine.succeed("journalctl --boot --grep 'Adding new partition 1 to partition table.' --identifier systemd-repart")
        '';
    }
  );

  factory-reset = runTest (
    { lib, ... }: {
      name = "systemd-repart-factory-reset";
      meta.maintainers = with lib.maintainers; [ willibutz ];

      nodes.machine =
        { lib, ... }:
        {
          imports = [
            common
            rootPartition
          ];

          # Add some padding to the root to put the new encrypted state partition into.
          image.repart.partitions."20-root".repartConfig.PaddingMinBytes = "64M";

          virtualisation = {
            useEFIBoot = true;
            tpm.enable = true;
            fileSystems = {
              "/state" = {
                device = "/dev/mapper/state";
                fsType = "ext4";
              };
            };
          };

          boot.initrd = {
            systemd = {
              # avoids reaching cryptsetup.target before recreation of the
              # "state" volume completed, during the factory reset and tries to
              # ensure that devices are retriggered before trying to work with them.
              services.systemd-repart.before = [
                "systemd-cryptsetup@state.service"
              ];
              services.systemd-factory-reset-complete.before = [
                "systemd-cryptsetup@state.service"
              ];
              repart.enable = true;
            };
            luks.devices = lib.mkVMOverride {
              state = {
                device = "/dev/disk/by-partlabel/state";
                crypttabExtraOpts = [ "tpm2-device=auto" ];
              };
            };
          };

          systemd.repart.partitions = {
            "10-state" = {
              Type = "linux-generic";
              Label = "state";
              Format = "ext4";
              Encrypt = "tpm2";
              TPM2PCRs = "platform-code";
              SizeMinBytes = "64M";
              SizeMaxBytes = "64M";
              FactoryReset = true;
            };
          };

          # doesn't actually reboot through the service because otherwise the test
          # instrumentation becomes very unreliable, instead uses machine.reboot()
          systemd.services.systemd-factory-reset-reboot.enable = false;
        };

      testScript =
        { nodes, ... }:
        # python
        ''
          ${useDiskImage nodes.machine}

          machine.start(allow_reboot=True)
          machine.wait_for_unit("default.target")

          first_uuid = machine.succeed("blkid -s UUID -o value /dev/disk/by-label/state")

          machine.succeed("mountpoint /state")
          machine.succeed("touch /state/foo")

          with subtest("factory reset requested through target"):
            machine.systemctl("start factory-reset.target")

          # reboot manually to keep control over test vm
          machine.reboot()
          machine.wait_for_unit("default.target")

          with subtest("state partition recreated and empty after reset"):
            second_uuid = machine.succeed("blkid -s UUID -o value /dev/disk/by-label/state")
            t.assertNotEqual(first_uuid, second_uuid)

            machine.succeed("mountpoint /state")
            machine.fail("test -e /state/foo")
        '';
    }
  );

}
