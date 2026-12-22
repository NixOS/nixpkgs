{
  lib,
  stdenv,
  fetchurl,
  cargo,
  cmake,
  corrosion,
  ninja,
  pkg-config,
  perl,
  python3,
  protobuf,
  rustc,
  rustPlatform,
  zlib,
  gtest,
  brotli,
  lz4,
  zstd,
  libusb1,
  pcre2,
  fmt,
}:

let
  pythonEnv = python3.withPackages (ps: [ ps.protobuf ]);
in

stdenv.mkDerivation (finalAttrs: {
  pname = "android-tools";
  version = "37.0.1";

  src = fetchurl {
    url = "https://github.com/nmeum/android-tools/releases/download/${finalAttrs.version}/android-tools-${finalAttrs.version}.tar.xz";
    hash = "sha256-v5ZH3Zzf6/lUB2XAdcACtKViuukR0ibvR75Ns4o3zAM=";
  };

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./Cargo.lock;
  };

  cargoRoot = "vendor/adb/client/adbmdns";

  postPatch = ''
    ln -s ${finalAttrs.cargoDeps.lockFile} vendor/adb/client/adbmdns/Cargo.lock
  '';

  nativeBuildInputs = [
    cargo
    cmake
    ninja
    pkg-config
    perl
    rustc
    rustPlatform.cargoSetupHook
  ];
  buildInputs = [
    corrosion
    protobuf
    zlib
    gtest
    brotli
    lz4
    zstd
    libusb1
    pcre2
    fmt
  ];
  propagatedBuildInputs = [ pythonEnv ];

  cmakeFlags = [
    (lib.cmakeBool "ANDROID_TOOLS_ADB_ENABLE_MDNS" true)
  ];

  meta = {
    description = "Android SDK platform tools";
    longDescription = ''
      Android SDK Platform-Tools is a component for the Android SDK. It
      includes tools that interface with the Android platform, such as adb and
      fastboot. These tools are required for Android app development. They're
      also needed if you want to unlock your device bootloader and flash it
      with a new system image.
      Currently the following tools are supported:
      - adb
      - fastboot
      - mke2fs.android (required by fastboot)
      - simg2img, img2simg, append2simg
      - lpdump, lpmake, lpadd, lpflash, lpunpack
      - mkbootimg, unpack_bootimg, repack_bootimg, avbtool
      - mkdtboimg
    '';
    # https://developer.android.com/studio/command-line#tools-platform
    # https://developer.android.com/studio/releases/platform-tools
    homepage = "https://github.com/nmeum/android-tools";
    license = with lib.licenses; [
      asl20
      unicode-dfs-2015
      mit
    ];
    platforms = lib.platforms.unix;
    teams = [ lib.teams.android ];
  };
})
