bcachefs-tools:
{
  stdenv,
  cargo,
  kernelModuleMakeFlags,
  kernel,
  rustPlatform,
}:

stdenv.mkDerivation {
  pname = "bcachefs";
  version = "${kernel.version}-${bcachefs-tools.version}";

  __structuredAttrs = true;
  strictDeps = true;

  src = bcachefs-tools.dkms;

  nativeBuildInputs = kernel.moduleBuildDependencies ++ [
    cargo
    rustPlatform.bindgenHook
  ];

  enableParallelBuilding = true;

  makeFlags = kernelModuleMakeFlags ++ [
    "KDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "RUST_LIB_SRC=${rustPlatform.rustLibSrc}"
    "KRUSTFLAGS+=--remap-path-prefix=${rustPlatform.rustLibSrc}/=/rust-lib-src/"
  ];


  installPhase = ''
    runHook preInstall
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M=$(pwd) modules_install "''${makeFlags[@]}" "''${installFlags[@]}"
    runHook postInstall
  '';

  passthru = {
    inherit (bcachefs-tools.passthru) tests;
  };

  meta = {
    description = "out-of-tree bcachefs kernel module";

    inherit (bcachefs-tools.meta)
      homepage
      downloadPage
      license
      maintainers
      platforms
      ;

    broken = kernel.kernelOlder "6.16" || kernel.kernelAtLeast "7.5";
  };
}
