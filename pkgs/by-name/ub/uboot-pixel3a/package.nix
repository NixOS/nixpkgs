{
  lib,
  buildUBoot,
  mkbootimg-osm0sis,
}:
let
  dtb = "qcom/sdm670-google-sargo";
in
buildUBoot {
  # scan userdata partition for subpartitions
  prePatch = ''
    substituteInPlace board/qualcomm/qcom-phone.env --replace-fail \
      'preboot=scsi scan' \
      'preboot=${
        lib.concatStringsSep "; " [
          "mmc rescan"
          "part start mmc 0 userdata userdata_start"
          "part size mmc 0 userdata userdata_size"
          "blkmap create root"
          "blkmap map root 0 0x\${userdata_size} linear mmc 0 0x\${userdata_start}"
        ]
      }'
  '';

  defconfig = lib.concatStringsSep " " [
    "qcom_defconfig"
    "qcom-phone.config"
    "google-pixel.config"
  ];

  # blkmap let's us boot from subpartitions
  extraConfig = ''
    CONFIG_DEFAULT_DEVICE_TREE=qcom/sdm670-google-sargo
    CONFIG_BLKMAP=y
    CONFIG_CMD_BLKMAP=y
  '';

  preInstall = ''
    gzip -c u-boot-nodtb.bin > u-boot-nodtb.bin.gz
    cat u-boot-nodtb.bin.gz dts/upstream/src/arm64/${dtb}.dtb > uboot-dtb
    ${lib.getExe mkbootimg-osm0sis} --base 0x0 --kernel_offset 0x8000 \
      --pagesize 2048 --kernel uboot-dtb -o u-boot.img
  '';

  filesToInstall = [
    "u-boot.img"
  ];

  strictDeps = true;

  extraMeta = {
    platforms = [ "aarch64-linux" ];
    longDescription = ''
      Second-stage boot loader for the Google Pixel 3a (sargo).

      Flashing instructions:
      1. Reboot into the bootloader mode (Power + Volume Down)
      2. Flash U-Boot: `fastboot flash boot u-boot.img`
      3. Erase the dtbo partition: `fastboot erase dtbo`
      4. Reboot: `fastboot reboot`
    '';
  };
}
