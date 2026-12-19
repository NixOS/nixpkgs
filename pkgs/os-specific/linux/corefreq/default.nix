{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  # See the official readme for a list of optional flags:
  # https://github.com/cyring/CoreFreq/blob/master/README.md
  extraFlags ? [ ],
}:

let
  KERNELREL = "${kernel.dev}/lib/modules/${kernel.modDirVersion}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "corefreq";
  version = "2.1.2";

  src = fetchFromGitHub {
    owner = "cyring";
    repo = "CoreFreq";
    tag = finalAttrs.version;
    hash = "sha256-nCkQ03/h3uP0KcX1sTaOdaB1Eh9tBZgLnJu8AoRAa04=";
  };

  nativeBuildInputs = kernel.moduleBuildDependencies;

  env.NIX_CFLAGS_COMPILE = "-I${finalAttrs.src}/${stdenv.hostPlatform.qemuArch}";

  makeFlags =
    kernelModuleMakeFlags
    ++ [
      "KERNELREL=${kernel.dev}/lib/modules/${kernel.modDirVersion}"
      "KERNELDIR=${KERNELREL}/build"
      "INSTALL_MOD_PATH=$(out)"
      "INSTALL_MOD_DIR=updates"
      "CC=${stdenv.cc.targetPrefix}cc"
      "PREFIX=$(out)"
    ]
    ++ extraFlags;

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KERNELREL}/build"
    "M=$(PWD)/build"
  ];

  postInstall = ''
    mkdir $out/bin
    install -Dm555 $(pwd)/build/corefreq-cli $(pwd)/build/corefreqd $out/bin/
  '';

  meta = {
    description = "CPU monitoring and tuning software designed for 64-bit processors";
    homepage = "https://github.com/cyring/CoreFreq";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ mrene ];
    mainProgram = "corefreq-cli";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
