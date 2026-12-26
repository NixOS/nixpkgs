{
  lib,
  stdenv,
  fetchurl,
  kernel,
  kernelModuleMakeFlags,
  pahole,
}:

let
  KDIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation (
  import ./common.nix {
    inherit fetchurl lib;
    pname = "linux-gpib-kernel";
  }
  // {

    postPatch = ''
      sed -i 's@/sbin/depmod -A@@g' Makefile
    '';

    buildInputs = [ pahole ] ++ kernel.moduleBuildDependencies;

    makeFlags = kernelModuleMakeFlags ++ [
      "LINUX_SRCDIR=${KDIR}/build"
      "LINUX_SSRCDIR=${KDIR}/source"
      "INSTALL_MOD_PATH=${placeholder "out"}"
      "INSTALL_MOD_DIR=gpib"
    ];

    installTargets = [ "modules_install" ];

    installFlags = [
      "-C"
      "${KDIR}/build"
      "M=$(PWD)/drivers/gpib"
    ];
  }
)
