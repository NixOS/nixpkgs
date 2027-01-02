{
  stdenv,
  lib,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
}:

let
  KDIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ch9344";
  version = "2.3";

  src = fetchFromGitHub {
    owner = "WCHSoftGroup";
    repo = "ch9344ser_linux";
    rev = "e0a38c4f4f9d4c1f5e2e3a352b7b1010b33aa322";
    hash = "sha256-ldYoGmG9DAjASl3xL8djeZ8jRHlcBQdAt0KYAr53epI=";
  };

  patches = [
    ./fix-linux-6-12-build.patch
    ./fix-linux-6-15-build.patch
    ./fix-linux-6-16-build.patch
  ];

  sourceRoot = "${finalAttrs.src.name}/driver";

  preBuild = ''
    substituteInPlace Makefile --replace "KERNELDIR :=" "KERNELDIR ?="
  '';

  hardeningDisable = [ "pic" ];
  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = kernelModuleMakeFlags ++ [
    "KERNELDIR=${KDIR}/build"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=usb/serial"
  ];

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KDIR}/build"
    "M=$(PWD)"
  ];

  meta = {
    homepage = "https://www.wch-ic.com/";
    downloadPage = "https://github.com/WCHSoftGroup/ch9344ser_linux";
    description = "WCH CH9344/CH348 UART driver";
    longDescription = ''
      A kernel module for WinChipHead CH9344/CH348 USB To Multi Serial Ports controller.
    '';
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ RadxaYuntian ];
  };
})
