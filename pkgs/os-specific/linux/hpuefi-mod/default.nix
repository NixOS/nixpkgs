{
  stdenv,
  fetchzip,
  kernel,
  kernelModuleMakeFlags,
  lib,
}:

let
  KDIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hpuefi-mod";
  version = "3.05";

  src = fetchzip {
    url = "https://ftp.hp.com/pub/softpaq/sp150501-151000/sp150953.tgz";
    hash = "sha256-ofzqu5Y2g+QU0myJ4SF39ZJGXH1zXzX1Ys2FhXVTQKE=";
    stripRoot = false;
  };

  nativeBuildInputs = kernel.moduleBuildDependencies;
  strictDeps = true;

  makeFlags = kernelModuleMakeFlags ++ [
    "KVERS=${kernel.modDirVersion}"
    "KSRC=${KDIR}/build"
    "INSTALL_MOD_DIR=kernel/drivers/hpuefi"
    "DESTDIR=$(out)"
    "INSTALL_MOD_PATH=$(out)"
  ];

  unpackPhase = ''
    tar -xzf "$src/non-rpms/hpuefi-mod-${finalAttrs.version}.tgz"
    cd hpuefi-mod-${finalAttrs.version}
  '';

  prePatch = ''
    substituteInPlace "Makefile" \
      --replace-fail depmod \#
  '';

  postPatch = ''
    substituteInPlace hpuefi.h \
      --replace-fail '&((p)->flags)' '(unsigned long *)&((p)->flags)'
  '';

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KDIR}/build"
    "M=$(PWD)"
  ];

  postInstall = ''
    install -Dm555 $(pwd)/mkdevhpuefi $out//lib/modules/${kernel.modDirVersion}/kernel/drivers/hpuefi
  '';

  meta = {
    homepage = "https://ftp.hp.com/pub/caps-softpaq/cmit/linuxtools/HP_LinuxTools.html";
    description = "Kernel module for managing BIOS settings and updating BIOS firmware on supported HP computers";
    license = lib.licenses.gpl2Only; # See "License" section in ./non-rpms/hpuefi-mod-*.tgz/README
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [ tomodachi94 ];
  };
})
