{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  nix-update-script,
}:

let
  KDIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hid-ite8291r3";
  version = "0-unstable-2026-07-31";

  src = fetchFromGitHub {
    owner = "pobrn";
    repo = "hid-ite8291r3";
    rev = "1e1f01b5d8d0e45d70275a0dc29369002c39eb39";
    hash = "sha256-EyBZ1qhg7ebVdkHtQD6iBQpRjPJbJLYxjfECx1EffK0=";
  };

  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = kernelModuleMakeFlags ++ [
    "VERSION=${finalAttrs.version}"
    "KDIR=${KDIR}/build"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=extra"
  ];

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KDIR}/build"
    "M=$(PWD)"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Linux driver for the ITE 8291 RGB keyboard backlight controller";
    homepage = "https://github.com/pobrn/hid-ite8291r3/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ aacebedo ];
    platforms = lib.platforms.linux;
    broken = kernel.kernelOlder "5.9";
  };
})
