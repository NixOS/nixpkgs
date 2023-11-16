{
  runCommand,
  grub2_coreboot,
}:
runCommand "grub2-elf"
  {
    nativeBuildInputs = [
      grub2_coreboot
    ];
    strictDeps = true;
    __structuredAttrs = true;
  }

  # NOTE: grub_coreboot.cfg only instructs grub to load etc/grub.cfg from cbfs
  # like this
  #
  # if test -f (cbfsdisk)/etc/grub.cfg; then
  #   source (cbfsdisk)/etc/grub.cfg
  # fi

  ''
    # grub-mkstandalone silently ignores missing inputs
    test -f ${grub2_coreboot.src}/coreboot.cfg || { echo "coreboot.cfg not found"; exit 1; }

    grub-mkstandalone \
      -O i386-coreboot  \
      -o $out \
      --modules='ahci pata ehci uhci ohci usb_keyboard usbms part_msdos ext2 fat at_keyboard part_gpt usbserial_usbdebug cbfs' \
      --locales= \
      /boot/grub/grub.cfg=${grub2_coreboot.src}/coreboot.cfg
  ''
