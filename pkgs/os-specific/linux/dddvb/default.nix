{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
}:

let
  KDIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dddvb";
  version = "0.9.42";

  src = fetchFromGitHub {
    owner = "DigitalDevices";
    repo = "dddvb";
    tag = finalAttrs.version;
    hash = "sha256-8S0oEvkNVYIwAKkBZNR/rJ8A+1PG20zautj+JH/sVts=";
  };

  postPatch = ''
    sed -i '/depmod/d' Makefile
  '';

  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = kernelModuleMakeFlags ++ [
    "KDIR=${KDIR}/build"
    "INSTALL_MOD_PATH=$(out)"
    "INSTALL_MOD_DIR=updates"
    "CFLAGS=-Wall -Wno-unused -Wno-format -Wno-format-security" # package requires -Wno-format which collides with -Wformat-security
    "CC=${stdenv.cc.targetPrefix}cc"
    "MDIR=$(out)"
  ];

  enableParallelBuilding = true;

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KDIR}/build"
    "M=$(PWD)"
  ];

  meta = {
    homepage = "https://github.com/DigitalDevices/dddvb";
    description = "Device driver for all Digital Devices DVB demodulator and modulator cards";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
