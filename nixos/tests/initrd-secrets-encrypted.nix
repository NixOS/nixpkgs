{
  pkgs,
  ...
}:
let
  secretText = "uhh-ooh-uhh-security";
  secret = pkgs.writeText "initrd-secret" secretText;
in
{
  name = "initrd-secrets-encrypted";

  meta.broken = pkgs.stdenv.hostPlatform.isAarch64;

  nodes.machine =
    { pkgs, ... }:
    {
      virtualisation.useBootLoader = true;
      virtualisation.useBIOSBoot = true;
      virtualisation.tpm.enable = true;

      boot.initrd.systemd.tpm2.enable = true;
      boot.loader.grub.enable = true;
      boot.loader.grub.copyKernels = true;
      environment.systemPackages = with pkgs; [
        coreutils
        findutils
        gnugrep
        zstd
      ];
      # The main generation has no initrd credentials, so the bootloader
      # installation performed during the sandboxed image build succeeds
      # without a TPM. The encrypted credentials are installed at runtime,
      # when the emulated TPM is available.
      specialisation.encrypted.configuration = {
        boot.initrd.credentials.creds."/test" = secret;
        # During the image build auto-initrd falls back to the null key;
        # installing the bootloader at runtime with the TPM present uses TPM2.
        boot.initrd.credentials.key = "auto-initrd";

        boot.initrd.kernelModules = [ "tpm_tis" ];
        boot.initrd.systemd.services.initrd-nixos-copy-secrets = {
          wants = [ "tpm2.target" ];
          after = [
            "systemd-modules-load.service"
            "tpm2.target"
          ];
        };

        testing.initrdBackdoor = true;

        # Hold the decryption service until the test has checked the initrd.
        boot.initrd.systemd.services.hold-before-decrypt = {
          wantedBy = [ "sysinit.target" ];
          before = [ "initrd-nixos-copy-secrets.service" ];
          unitConfig.DefaultDependencies = false;
          script = ''
            export PATH=/bin:/sbin
            touch /run/hold-before-decrypt
            while [ ! -e /run/release-decrypt ]; do
              sleep 0.1
            done
          '';
          serviceConfig.Type = "oneshot";
        };
      };
    };

  testScript =
    { nodes, ... }:
    let
      encryptedSystem = nodes.machine.specialisation.encrypted.configuration.system.build.toplevel;
    in
    # python
    ''
      machine.wait_for_unit("multi-user.target")

      with subtest("install an encrypted generation at runtime"):
        switch_output = machine.succeed(
          "${encryptedSystem}/bin/switch-to-configuration boot 2>&1"
        )
        assert "Using a null key" not in switch_output, switch_output
        assert "TPM2 sealing didn't work" not in switch_output, switch_output
        machine.succeed("sync")

      with subtest("boot partition artifacts contain no plaintext secret"):
        boot_files = machine.succeed(
          "${pkgs.findutils}/bin/find /boot -type f"
        ).splitlines()
        assert boot_files, "no files found on /boot"
        zstd_files = 0
        for boot_file in boot_files:
          machine.fail(
            f"${pkgs.gnugrep}/bin/grep -a -q -- '${secretText}' {boot_file}"
          )
          is_zstd = machine.succeed(
            f"if ${pkgs.zstd}/bin/zstd -t {boot_file} 2>/dev/null; then echo yes; else echo no; fi"
          ).strip()
          if is_zstd == "yes":
            zstd_files += 1
            machine.succeed(
              f"${pkgs.zstd}/bin/zstd -dc {boot_file} > /tmp/boot-artifact.decompressed"
            )
            machine.fail(
            "${pkgs.gnugrep}/bin/grep -a -q -- '${secretText}' /tmp/boot-artifact.decompressed"
            )
        assert zstd_files >= 2, boot_files
        assert any(path.endswith("-secrets") for path in boot_files), boot_files
        assert any(path.endswith("-initrd") for path in boot_files), boot_files

      machine.crash()

      with subtest("the initrd contains only ciphertext before the decryption service runs"):
        machine.wait_for_file("/run/hold-before-decrypt")
        machine.succeed("test -e /.initrd-secrets/test")
        machine.fail("test -e /test")
        ciphertext = machine.succeed("cat /.initrd-secrets/test")
        assert "${secretText}" not in ciphertext, ciphertext

      machine.succeed("touch /run/release-decrypt")
      machine.wait_for_unit("initrd.target")

      with subtest("the decryption service installs the plaintext credential"):
        assert machine.succeed("cat /test").strip() == "${secretText}"
    '';
}
