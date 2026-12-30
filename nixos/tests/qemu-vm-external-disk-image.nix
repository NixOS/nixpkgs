# Tests that you can boot from an external disk image with the qemu-vm module.
# "External" here means that the image was not produced within the qemu-vm
# module and relies on the fileSystems option also set outside the qemu-vm
# module. Most notably, this tests that you can stop the qemu-vm module from
# overriding fileSystems with virtualisation.fileSystems so you don't have to
# replicate the previously set fileSystems in virtualisation.fileSystems.

{ lib, ... }:

let
  externalModule =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        ../modules/image/repart.nix
        # Keep this as small as possible
        ../modules/profiles/minimal.nix
        # ../modules/profiles/perlless.nix
      ];

      fileSystems = {
        "/" = {
          device = "tmpfs";
          fsType = "tmpfs";
        };
        "/nix/store" = {
          device = "/dev/disk/by-partlabel/store";
          fsType = "erofs";
        };
      };

      image.repart = {
        enable = true;
        name = "image";
        partitions = {
          "esp" = {
            contents = {
              "/EFI/BOOT/BOOT${lib.toUpper pkgs.stdenv.hostPlatform.efiArch}.EFI".source =
                "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
            };
            repartConfig = {
              Type = "esp";
              Format = "vfat";
              Label = "esp";
              SizeMinBytes = if config.nixpkgs.hostPlatform.isx86_64 then "64M" else "96M";
            };
          };
          "store" = {
            storePaths = [ config.system.build.toplevel ];
            nixStorePrefix = "/";
            repartConfig = {
              Type = "linux-generic";
              Format = config.fileSystems."/nix/store".fsType;
              Label = "store";
              Compression = "zstd";
              CompressionLevel = "10";
              Minimize = "best";
            };
          };
        };
      };
    };
in
{
  name = "qemu-vm-external-disk-image";

  meta.maintainers = with lib.maintainers; [ nikstur ];

  nodes.machine =
    {
      lib,
      ...
    }:
    {
      virtualisation.directBoot.enable = false;
      virtualisation.mountHostNixStore = false;
      virtualisation.useEFIBoot = true;

      # This stops the qemu-vm module from overriding the fileSystems option
      # with virtualisation.fileSystems.
      virtualisation.fileSystems = lib.mkForce { };

      imports = [ externalModule ];
    };

  testScript =
    { nodes, ... }:
    ''
      import os
      import subprocess
      import tempfile

      tmp_disk_image = tempfile.NamedTemporaryFile()

      subprocess.run([
        "${nodes.machine.virtualisation.qemu.package}/bin/qemu-img",
        "create",
        "-f",
        "qcow2",
        "-b",
        "${nodes.machine.system.build.image}/${nodes.machine.image.filePath}",
        "-F",
        "raw",
        tmp_disk_image.name,
      ])

      # Set NIX_DISK_IMAGE so that the qemu script finds the right disk image.
      os.environ['NIX_DISK_IMAGE'] = tmp_disk_image.name

      machine.succeed("findmnt --kernel --source /dev/disk/by-partlabel/store --target /nix/store")

      # Make sure systemd boot didn't clobber this
      machine.succeed("[ ! -e /homeless-shelter ]")
    '';
}
