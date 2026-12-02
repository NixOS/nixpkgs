{
  lib,
  runCommand,
  fetchurl,
  python3,
  zstd,
  src,
  version,
}:

let
  # The pre-GSP packs are extracted from this build's proprietary kernel object.
  referenceVersion = "580.178.04";
  # 580 is the reference ABI, 620 the driver's default GSP ABI.
  gspVersions = [
    "580.178.04"
    "620.70.06"
  ];
  installers = {
    "580.178.04" = fetchurl {
      url = "https://download.nvidia.com/XFree86/Linux-x86_64/580.178.04/NVIDIA-Linux-x86_64-580.178.04-no-compat32.run";
      hash = "sha256-GDPIxcU0gd+rRt9ELD3ibsXUw1CE4D2UrZN0bSmJl1A=";
    };
    "620.70.06" = fetchurl {
      url = "https://download.nvidia.com/XFree86/Linux-x86_64/620.70.06/NVIDIA-Linux-x86_64-620.70.06-no-compat32.run";
      hash = "sha256-IIlNiYuDYi44Xc+5NNvWVkcfCeOIIncM9Mn+pBEpkPM=";
    };
  };
in
runCommand "nvdriver-firmware-${version}"
  {
    nativeBuildInputs = [
      python3
      zstd
    ];

    meta = {
      description = "NVIDIA firmware assets for nvdriver";
      homepage = "https://github.com/QuixiAI/nvdriver";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryFirmware ];
      platforms = lib.platforms.all;
      maintainers = with lib.maintainers; [ ccicnce113424 ];
    };
  }
  ''
    ${lib.concatStrings (
      lib.mapAttrsToList (nvidiaVersion: installer: ''
        mkdir -p nvidia-${nvidiaVersion}
        skip=$(sed -n 's/^skip=//p' ${installer})
        tail -n +"$skip" ${installer} \
          | zstd -dc \
          | tar -x -C nvidia-${nvidiaVersion} \
              kernel/nvidia/nv-kernel.o_binary \
              firmware/gsp_tu10x.bin \
              firmware/gsp_ga10x.bin \
              LICENSE
      '') installers
    )}

    python3 ${src}/tools/extract_gv100_firmware.py \
      --rm-object nvidia-${referenceVersion}/kernel/nvidia/nv-kernel.o_binary \
      --family all \
      --out packs/nvidia-rs/${referenceVersion}/gv100.fw \
      --manifest packs/gv100-firmware-pack.json

    install -d "$out/lib/firmware/nvidia-rs/${referenceVersion}"
    install -m644 packs/nvidia-rs/${referenceVersion}/*.fw \
      "$out/lib/firmware/nvidia-rs/${referenceVersion}/"

    ${lib.concatStrings (
      map (nvidiaVersion: ''
        install -d "$out/lib/firmware/nvidia/${nvidiaVersion}"
        install -m644 \
          nvidia-${nvidiaVersion}/firmware/gsp_tu10x.bin \
          nvidia-${nvidiaVersion}/firmware/gsp_ga10x.bin \
          "$out/lib/firmware/nvidia/${nvidiaVersion}/"
      '') gspVersions
    )}

    install -d "$out/share/licenses/nvdriver-firmware"
    ${lib.concatStrings (
      map (nvidiaVersion: ''
        install -m644 nvidia-${nvidiaVersion}/LICENSE \
          "$out/share/licenses/nvdriver-firmware/LICENSE-${nvidiaVersion}"
      '') gspVersions
    )}

    install -d "$out/share/nvdriver"
    install -m644 packs/gv100-firmware-pack.json "$out/share/nvdriver/"
  ''
