{
  stdenv,
  lib,
  fetchFromGitHub,
  linuxPackages,
  git,
  kernel ? linuxPackages.kernel,
  kernelModuleMakeFlags,
}:
stdenv.mkDerivation {
  pname = "msi-ec-kmods";
  version = "0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "MControlSuite";
    repo = "msi-ec";
    rev = "92102fc149707bc918cd9935eb80aca65c8310d6";
    hash = "sha256-RpuO0pPLUc1cpP58PSEP1wOl8+b9QJG5mRIxOloUxzE=";
  };

  dontMakeSourcesWritable = false;

  patches = [
    ./patches/makefile.patch
  ];

  hardeningDisable = [ "pic" ];

  makeFlags = kernelModuleMakeFlags ++ [
    "KERNELDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "INSTALL_MOD_PATH=$(out)"
  ];

  nativeBuildInputs = kernel.moduleBuildDependencies ++ [ git ];

  installTargets = [ "modules_install" ];

  enableParallelBuilding = true;

  meta = {
    description = "Kernel modules for MSI Embedded controller";
    homepage = "https://github.com/MControlSuite/msi-ec";
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.m1dugh ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    broken = kernel.kernelOlder "6.5";
  };
}
