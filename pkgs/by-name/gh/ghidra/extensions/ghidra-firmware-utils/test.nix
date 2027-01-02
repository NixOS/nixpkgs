{
  lib,
  runCommand,
  coreboot-utils,
  OVMF,
  ghidra,
  ghidra-firmware-utils,
}:

runCommand "ghidra-firmware-utils-test"
  {
    nativeBuildInputs = [
      coreboot-utils
      (ghidra.withExtensions (_: [ ghidra-firmware-utils ]))
    ];
    meta.platforms = lib.platforms.linux;
  }
  ''
    export HOME=$(mktemp -d)

    echo "hello from cbfs" > hello.txt
    echo "FLASH 64K { FMAP 4K COREBOOT(CBFS) }" > layout.fmd
    fmaptool layout.fmd layout.fmap
    cbfstool coreboot.rom create -M layout.fmap
    cbfstool coreboot.rom add-master-header
    cbfstool coreboot.rom add -f hello.txt -n hello.txt -t raw
    cbfstool coreboot.rom read -r COREBOOT -f coreboot.cbfs

    # analyzeHeadless exits successfully even if the script throws, so check the extracted files
    mkdir project
    ghidra-analyzeHeadless project test \
      -scriptPath ${./test-scripts} \
      -preScript ExtractImages.java \
        "$PWD/coreboot.rom" "$PWD/fmap" \
        "$PWD/coreboot.cbfs" "$PWD/cbfs" \
        ${OVMF.fd}/FV/OVMF_CODE.fd "$PWD/uefi"

    cmp coreboot.cbfs fmap/COREBOOT
    cmp hello.txt cbfs/hello.txt

    # SecMain is stored uncompressed, DxeCore in an LZMA-compressed volume
    for module in SecMain DxeCore; do
      image=$(find uefi -path "*- $module/PE32 Image Section")
      [[ $(head -c 2 "$image") == MZ ]]
    done

    touch $out
  ''
