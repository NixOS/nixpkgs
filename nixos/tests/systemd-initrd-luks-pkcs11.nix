{
  lib,
  config,
  hostPkgs,
  ...
}:
{
  name = "systemd-initrd-luks-pkcs11";
  meta.maintainers = [ lib.maintainers.jraygauthier ];

  qemu.package = hostPkgs.qemu_test.override { canokeySupport = true; };

  # Allow the test node to set nixpkgs.overlays for the vmTools workaround.
  node.pkgsReadOnly = false;

  nodes.machine =
    { pkgs, ... }:
    {
      # Temporary workaround: vmTools.initrdUtils omits libz.so.1. The disk
      # image builder only needs XZ support for its kernel modules.
      nixpkgs.overlays = [
        (_: prev: {
          vmTools = prev.vmTools.override {
            kmod = prev.kmod.overrideAttrs (old: {
              mesonFlags = old.mesonFlags ++ [ (lib.mesonEnable "zlib" false) ];
            });
          };
        })
      ];

      virtualisation = {
        emptyDiskImages = [ 128 ];
        useBootLoader = true;
        useEFIBoot = true;
        # With OHCI the CanoKey enumerates, but selecting the PIV applet
        # returns an empty CCID response.
        qemu.options = [ "-device qemu-xhci,id=usb-bus" ];
      };
      boot.loader.systemd-boot.enable = true;

      # Provision and enroll the card in stage 2 on the first boot.
      services.pcscd.enable = true;
      environment.etc."pkcs11/modules/opensc.module".text = ''
        module: ${pkgs.opensc}/lib/opensc-pkcs11.so
      '';
      environment.systemPackages = [
        pkgs.cryptsetup
        (pkgs.pcsc-tools.override { withGui = false; })
        pkgs.yubico-piv-tool
      ];

      specialisation.boot-luks.configuration = {
        testing.initrdBackdoor = true;
        boot.initrd.systemd.extraBin.systemd-reply-password =
          "${pkgs.systemd}/lib/systemd/systemd-reply-password";
        boot.initrd.systemd.pkcs11 = {
          enable = true;
          debug = true;
        };
        boot.initrd.luks.devices = lib.mkVMOverride {
          crypt-keys = {
            device = "/dev/vdb";
            crypttabExtraOpts = [
              "pkcs11-uri=auto"
              "token-timeout=10s"
            ];
          };
        };
      };
    };

  testScript =
    { nodes, ... }:
    let
      boot-luks = nodes.machine.specialisation.boot-luks.configuration.system.build.toplevel;
      p11-kit = lib.getExe config.node.pkgs.p11-kit;
    in
    # python
    ''
      import os
      from configparser import ConfigParser
      from datetime import timedelta
      from shlex import quote
      from unittest.mock import patch

      unit = r"systemd-cryptsetup@crypt\x2dkeys.service"
      pin = "123456"  # Factory PIV PIN on the emulated card.
      timeout = timedelta(minutes=2)


      def start_with_canokey() -> None:
          # QEMU runs in the machine's state directory. Reuse the same card
          # image across boots, but only attach it for the first two.
          card = "-device canokey,bus=usb-bus.0,file=canokey-file"
          with patch.dict(os.environ, QEMU_OPTS=card):
              machine.start()


      def answer_request(prompt: str, answer: str) -> None:
          # Serial prompts have no trailing newline, so the line-oriented
          # test driver may never see them. Answer systemd's request directly.
          request = ConfigParser(interpolation=None)
          request.read_string(machine.wait_until_succeeds(
              "cat /run/systemd/ask-password/ask.* 2>/dev/null", timeout=timeout
          ))
          ask = request["Ask"]
          assert ask["Message"].startswith(prompt), ask["Message"]
          machine.succeed(
              f"echo {quote(answer)} | systemd-reply-password 1 {quote(ask['Socket'])}"
          )


      with subtest("Provision the CanoKey and enroll its PIV key in LUKS2"):
          start_with_canokey()
          machine.wait_for_unit("multi-user.target")
          machine.wait_for_unit("pcscd.socket")
          # yubico-piv-tool opens the card even for list-readers.
          machine.wait_until_succeeds(
              "pcsc_scan -r | grep -i canokey", timeout=timedelta(seconds=30)
          )

          piv = "yubico-piv-tool -r canokey -s 9d"
          machine.succeed(
              f"{piv} -a generate -A RSA2048 -o /tmp/public.pem",
              f"{piv} -a verify-pin -P {pin} -a selfsign-certificate "
              "-S /CN=crypt-keys/ -i /tmp/public.pem -o /tmp/cert.pem",
              f"{piv} -a import-certificate -i /tmp/cert.pem",
              "echo -n secret | "
              "cryptsetup luksFormat -q --type luks2 --iter-time=1 /dev/vdb -",
              # Select the only hardware token. An object ID alone can also
              # match the system trust store during enrollment.
              f"PASSWORD=secret PIN={pin} systemd-cryptenroll "
              "--pkcs11-token-uri=auto /dev/vdb",
              timeout=timeout,
          )
          header = machine.succeed("cryptsetup luksDump /dev/vdb")
          assert "systemd-pkcs11" in header, header
          machine.succeed("${boot-luks}/bin/switch-to-configuration boot", "sync")
          machine.crash()

      with subtest("Unlock with the PIV PIN alone"):
          start_with_canokey()
          answer_request("Please enter PIN for security token", pin)
          machine.wait_for_unit(unit, timeout=timeout)
          machine.wait_for_unit("initrd.target")
          machine.require_unit_state("pcscd.service")
          info = machine.get_unit_info(unit)
          assert "pcscd.socket" in info["Wants"].split()
          assert "pcscd.socket" in info["After"].split()
          assert "P11_KIT_DEBUG=all" in info["Environment"].split()

      with subtest("The idle mapping survives socket shutdown and switch-root"):
          # An encrypted root would be busy and could mask a premature detach.
          machine.wait_until_succeeds(
              "test -b /dev/mapper/crypt-keys", timeout=timeout
          )
          machine.succeed("systemctl stop pcscd.socket")
          machine.require_unit_state("pcscd.service", "inactive")
          machine.require_unit_state(unit)
          machine.switch_root()
          machine.wait_for_unit("multi-user.target")
          machine.succeed("cryptsetup status crypt-keys")
          machine.shutdown()

      with subtest("Cryptsetup falls back to a password without the token"):
          machine.start()
          answer_request("Please enter passphrase for disk crypt-keys", "secret")
          machine.wait_for_unit(unit, timeout=timeout)
          machine.wait_for_unit("initrd.target")

          # Check before p11-kit can activate pcscd itself.
          machine.require_unit_state("pcscd.service")

      with subtest("p11-kit initializes OpenSC even without a token"):
          modules = machine.succeed("${p11-kit} list-modules")
          assert "opensc-pkcs11.so" in modules, modules

      with subtest("The idle mapping survives normal initrd cleanup"):
          machine.succeed("test -b /dev/mapper/crypt-keys")
          machine.switch_root()
          machine.wait_for_unit("multi-user.target")
          machine.succeed("cryptsetup status crypt-keys")
    '';
}
