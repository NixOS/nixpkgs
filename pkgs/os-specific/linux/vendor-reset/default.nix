{
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  lib,
  kmod,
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

  prePatch = ''
    substituteInPlace udev/99-vendor-reset.rules --replace-fail /sbin/modprobe ${kmod}/bin/modprobe
  '';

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

  postInstall = ''
    mkdir -p $out/lib/udev/rules.d/
    install -Dm444 udev/99-vendor-reset.rules $out/lib/udev/rules.d/
  '';

  meta = {
    description = "Linux kernel vendor specific hardware reset module";
    homepage = "https://github.com/gnif/vendor-reset";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    broken = kernel.kernelOlder "4.19";
  };
}
