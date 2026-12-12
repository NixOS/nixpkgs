{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  kmod,
  liburcu,
  util-linuxMinimal,
  zlib,
  zstd,
  lz4,
  cargo,
  rustc,
  rustPlatform,
  systemd,
  systemdSupport ? lib.meta.availableOn stdenv.hostPlatform systemd,
  jq,
  makeWrapper,
  nix-update-script,
  versionCheckHook,
  nixosTests,
  installShellFiles,
  udevCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bcachefs-tools";
  version = "1.40.2";

  src = fetchFromGitHub {
    owner = "koverstreet";
    repo = "bcachefs-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-z1mmmYbUSUMzrXvc2OHP9fBs8xZgz1aRg3dx3So7oMo=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src;
    hash = "sha256-GyrJmoLKAa/OImk4ARmBbVXXTqlJrBfDyERXagm8A50=";
  };

  postPatch = ''
    substituteInPlace src/commands/mount.rs src/commands/format_util.rs \
      --replace-fail 'std::process::Command::new("modprobe")' 'std::process::Command::new("${lib.getExe' kmod "modprobe"}")'
    substituteInPlace Makefile \
      --replace-fail '$(CARGO) run' '$(CARGO) run --target ${stdenv.buildPlatform.rust.rustcTarget}'
  ''
  + lib.optionalString systemdSupport ''
    substituteInPlace src/commands/fusemount.rs \
      --replace-fail 'c"libsystemd.so.0"' 'c"${lib.getLib systemd}/lib/libsystemd.so.0"'
  '';

  nativeBuildInputs = [
    pkg-config
    cargo
    rustc
    rustPlatform.cargoSetupHook
    rustPlatform.bindgenHook
    jq
    makeWrapper
    installShellFiles
  ];

  buildInputs = [
    lz4
    liburcu
    util-linuxMinimal
    zstd
    zlib
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "VERSION=${finalAttrs.version}"
    "INITRAMFS_DIR=${placeholder "out"}/etc/initramfs-tools"
    "DKMSDIR=${placeholder "dkms"}"

    # While adding systemdMinimal and udev to buildInputs would let the Makefile
    # set these automatically using the paths in systemd.pc and udev.pc, they
    # would point to systemdMinimal and udev's /lib instead of ours.
    "PKGCONFIG_GENERATORDIR=$(out)/lib/systemd/system-generators"
    "PKGCONFIG_SERVICEDIR=$(out)/lib/systemd/system"
    "PKGCONFIG_UDEVDIR=$(out)/lib/udev"
  ];

  enableParallelBuilding = true;

  installFlags = [
    "install"
    "install_dkms"
  ];

  env = {
    CARGO_BUILD_TARGET = stdenv.hostPlatform.rust.rustcTargetSpec;
    "CARGO_TARGET_${stdenv.hostPlatform.rust.cargoEnvVarTarget}_LINKER" = "${stdenv.cc.targetPrefix}cc";
  }
  // lib.optionalAttrs systemdSupport {
    SYSTEMD_ASK_PASSWORD = lib.getExe' systemd "systemd-ask-password";
  };

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    udevCheckHook
    versionCheckHook
  ];
  versionCheckProgramArg = "version";

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd bcachefs \
      --bash <($out/sbin/bcachefs completions bash) \
      --zsh  <($out/sbin/bcachefs completions zsh) \
      --fish <($out/sbin/bcachefs completions fish)
  '';

  outputs = [
    "out"
    "dkms"
  ];

  passthru = {
    # See NOTE in linux-kernels.nix
    kernelModule = import ./kernel-module.nix finalAttrs.finalPackage;

    tests = {
      smoke-test = nixosTests.bcachefs;
      inherit (nixosTests.installer)
        bcachefsSimple
        bcachefsEncrypted
        bcachefsMulti
        bcachefsEncryptedLatestKernel
        bcachefsEncryptedRcKernel
        ;
    };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Tool for managing bcachefs filesystems";
    homepage = "https://bcachefs.org/";
    downloadPage = "https://github.com/koverstreet/bcachefs-tools";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      davidak
      johnrtitor
    ];
    platforms = lib.platforms.linux;
    mainProgram = "bcachefs";
  };
})
