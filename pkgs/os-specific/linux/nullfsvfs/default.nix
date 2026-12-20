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
  pname = "nullfsvfs";
  version = "0.28";

  src = fetchFromGitHub {
    owner = "abbbi";
    repo = "nullfsvfs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bKSJRrWpkMvDrsg24ZIDXwed3+rlPyaYkIz4KQ05Q0w=";
  };

  hardeningDisable = [ "pic" ];

  enableParallelBuilding = true;

  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = kernelModuleMakeFlags ++ [
    "KVER=${kernel.modDirVersion}"
    "KDIR=${KDIR}"
    "KSRC=${KDIR}/build"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=kernel/fs/nullfsvfs"
  ];

  prePatch = ''
    substituteInPlace "Makefile" \
      --replace-fail "/lib/modules/\$(shell uname -r)/build" "\$(KSRC)"
  '';

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KDIR}/build"
    "M=$(PWD)"
  ];

  meta = {
    broken = kernel.kernelAtLeast "7.4";
    description = "Virtual black hole file system that behaves like /dev/null";
    homepage = "https://github.com/abbbi/nullfsvfs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ callumio ];
  };
})
