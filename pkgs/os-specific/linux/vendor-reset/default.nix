{
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  lib,
}:

let
  KDIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation {
  pname = "vendor-reset";
  version = "unstable-2026-06-29-${kernel.version}";

  src = fetchFromGitHub {
    owner = "gnif";
    repo = "vendor-reset";
    rev = "cbb4dd50926337e0f9fe1dd1e8a74aa5cb3448a7";
    hash = "sha256-oOiMXIARMSDWm/PChfPV/hJEHe1258Infu4NXC6okn8=";
  };

  enableParallelBuilding = true;

  nativeBuildInputs = kernel.moduleBuildDependencies;

  hardeningDisable = [ "pic" ];

  makeFlags = kernelModuleMakeFlags ++ [
    "KVER=${kernel.modDirVersion}"
    "KDIR=${KDIR}/build"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=kernel/drivers/misc"
  ];

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KDIR}/build"
    "M=$(PWD)"
  ];

  meta = {
    description = "Linux kernel vendor specific hardware reset module";
    homepage = "https://github.com/gnif/vendor-reset";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    broken = kernel.kernelOlder "4.19";
  };
}
