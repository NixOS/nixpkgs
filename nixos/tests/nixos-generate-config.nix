{ lib, pkgs, ... }:
{
  name = "nixos-generate-config";
  meta.maintainers = with lib.maintainers; [ basvandijk ];
  nodes.machine = {
    system.nixos-generate-config.configuration = ''
      # OVERRIDDEN
      { config, pkgs, ... }: {
        imports = [ ./hardware-configuration.nix ];
      $bootLoaderConfig
      $desktopConfiguration
      }
    '';

    system.nixos-generate-config.desktopConfiguration = [
      ''
        # DESKTOP
        services.displayManager.gdm.enable = true;
        services.desktopManager.gnome.enable = true;
      ''
    ];

    nix.enable = true; # disabled by default. See all-tests.nix / tag(no-nix-by-default)

    environment.systemPackages = [ pkgs.cryptsetup ];
    virtualisation.emptyDiskImages = [
      64
      64
    ];
  };
  testScript = ''
    start_all()
    machine.wait_for_unit("multi-user.target")
    machine.succeed("nixos-generate-config")

    machine.succeed("nix-instantiate --parse /etc/nixos/configuration.nix /etc/nixos/hardware-configuration.nix")

    # Test if the configuration really is overridden
    machine.succeed("grep 'OVERRIDDEN' /etc/nixos/configuration.nix")

    # Test if desktop configuration really is overridden
    machine.succeed("grep 'DESKTOP' /etc/nixos/configuration.nix")

    # Test of if the Perl variable $bootLoaderConfig is spliced correctly:
    machine.succeed(
        "grep 'boot\\.loader\\.grub\\.enable = true;' /etc/nixos/configuration.nix"
    )

    # Test if the Perl variable $desktopConfiguration is spliced correctly
    machine.succeed(
        "grep 'services\\.desktopManager\\.gnome\\.enable = true;' /etc/nixos/configuration.nix"
    )

    machine.succeed("rm -rf /etc/nixos")
    machine.succeed("nixos-generate-config --flake")
    machine.succeed("nix-instantiate --parse /etc/nixos/flake.nix /etc/nixos/configuration.nix /etc/nixos/hardware-configuration.nix")

    machine.succeed("mv /etc/nixos /etc/nixos-with-flake-arg")
    machine.succeed("printf '[Defaults]\nFlake = 1\n' > /etc/nixos-generate-config.conf")
    machine.succeed("nixos-generate-config")
    machine.succeed("nix-instantiate --parse /etc/nixos/flake.nix /etc/nixos/configuration.nix /etc/nixos/hardware-configuration.nix")
    machine.succeed("diff -r /etc/nixos /etc/nixos-with-flake-arg")

    with subtest("Swap on LUKS gets a boot.initrd.luks.devices entry"):
        machine.succeed(
            "echo -n supersecret | cryptsetup luksFormat -q --pbkdf pbkdf2 --pbkdf-force-iterations 1000 /dev/vdb -",
            "echo -n supersecret | cryptsetup open --key-file - /dev/vdb cryptswap",
            # Like swapDevices.*.randomEncryption, which has no LUKS header to open in the initrd
            "cryptsetup open --type plain --key-file /dev/urandom /dev/vdc randomswap",
            "mkswap /dev/mapper/cryptswap",
            "mkswap /dev/mapper/randomswap",
            "swapon /dev/mapper/cryptswap /dev/mapper/randomswap",
            "udevadm settle",
        )
        uuid = machine.succeed("cryptsetup luksUUID /dev/vdb").strip()
        config = machine.succeed("nixos-generate-config --show-hardware-config")
        print(config)
        assert '{ device = "/dev/mapper/cryptswap"; }' in config
        assert '{ device = "/dev/mapper/randomswap"; }' in config
        assert (
            f'boot.initrd.luks.devices."cryptswap".device = "/dev/disk/by-uuid/{uuid}";'
            in config
        )
        assert 'boot.initrd.luks.devices."randomswap"' not in config
        machine.succeed("nixos-generate-config --show-hardware-config | nix-instantiate --parse -")
  '';
}
