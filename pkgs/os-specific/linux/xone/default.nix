{
  stdenv,
  lib,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  nixosTests,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xone";
  version = "0.6.2";

  src = fetchFromGitHub {
    owner = "dlundqvist";
    repo = "xone";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rBGXDXx3PkuN+qSsl/oWJrqsdaUtoxowxe4OB6w3hFw=";
  };

  # The existing version guard catches our kernel 6.6 builds, and this fixes it
  # The error:
  # /build/source/transport/dongle.c:2288:10: error: 'struct usb_driver' has no member named 'drvwrap'
  patches = lib.optionals (lib.versionOlder kernel.version "6.8") [
    ./linux-6.6.patch
  ];

  setSourceRoot = ''
    export sourceRoot=$(pwd)/${finalAttrs.src.name}
  '';

  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "M=$(sourceRoot)"
    "VERSION=${finalAttrs.version}"
  ];

  enableParallelBuilding = true;
  buildFlags = [ "modules" ];
  installFlags = [ "INSTALL_MOD_PATH=${placeholder "out"}" ];
  installTargets = [ "modules_install" ];

  passthru.tests.xone = nixosTests.xone;

  meta = {
    changelog = "https://github.com/dlundqvist/xone/releases/tag/${finalAttrs.src.tag}";
    description = "Linux kernel driver for Xbox One and Xbox Series X|S accessories";
    homepage = "https://github.com/dlundqvist/xone";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      rhysmdnz
      fazzi
    ];
    platforms = lib.platforms.linux;
    broken = kernel.kernelOlder "6.5";
  };
})
