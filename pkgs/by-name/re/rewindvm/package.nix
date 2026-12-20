{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  callPackage,
  installShellFiles,
  makeBinaryWrapper,
  nix-update-script,
  pkg-config,
  versionCheckHook,
  cpio,
  erofs-utils,
  gdb,
  gnutar,
  nixseparatedebuginfod2,
  zstd,

  # Kconfig fragment merged over the guest kernel's config.
  guestKernelExtraConfig ? "",
}:

let
  # nix is taken from the user's PATH.
  runtimeTools = [
    erofs-utils
    gnutar
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rewindvm";
  version = "0.20.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fzakaria";
    repo = "rewindvm";
    tag = "v${finalAttrs.version}";
    # docs and site quote store paths, which a fixed-output derivation
    # may not reference.
    postFetch = ''
      rm -r $out/docs $out/site
    '';
    hash = "sha256-KWO3ZCoBejUVRMIy7IlCEsGTM3YrTn/dHzenhNQI2Z8=";
  };

  cargoHash = "sha256-yUTkNtZk3TiAcgj+weDQRGZvK2VLjn7lh1sFYUy31cQ=";

  # The desktop app in crates/rewind-app is a separate workspace and is
  # not packaged.
  cargoBuildFlags = [
    "--package"
    "rewind"
  ];
  cargoTestFlags = [ "--workspace" ];

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [ zstd ];

  nativeCheckInputs = [
    cpio
    erofs-utils
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd rewind \
      --bash <($out/bin/rewind generate completions bash) \
      --zsh <($out/bin/rewind generate completions zsh) \
      --fish <($out/bin/rewind generate completions fish)

    $out/bin/rewind generate man man
    installManPage man/*.1
  '';

  postFixup =
    let
      inherit (finalAttrs.passthru) kernel guest;

      # Only `rewind gdb` uses these two paths, and realises them on first
      # use. Dropping the context keeps them out of the closure.
      kernelDebug = builtins.unsafeDiscardStringContext "${kernel.debug}";
      debuginfod = builtins.unsafeDiscardStringContext (lib.getExe nixseparatedebuginfod2);
    in
    ''
      # `rewind build` reads the guest from $REWIND_RUNTIME/share/rewind.
      mkdir -p $out/share/rewind
      ln -s ${kernel}/vmlinux $out/share/rewind/vmlinux
      ln -s ${guest.initrd}/initrd $out/share/rewind/initrd

      wrapProgram $out/bin/rewind \
        --prefix PATH : ${lib.makeBinPath runtimeTools} \
        --set REWIND_RUNTIME $out \
        --set-default REWIND_KERNEL ${kernel}/vmlinux \
        --set-default REWIND_INITRD ${guest.initrd}/initrd \
        --set-default REWIND_KERNEL_DEBUG ${kernelDebug} \
        --set-default REWIND_DEBUGINFOD ${debuginfod} \
        --set-default REWIND_GDB ${lib.getExe gdb}
    '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    kernel = callPackage ./kernel.nix {
      rewindvmSrc = finalAttrs.src;
      extraConfig = guestKernelExtraConfig;
    };
    guest = callPackage ./guest.nix {
      rewindvmSrc = finalAttrs.src;
    };

    # functions to build a derivation in the vm
    lib = callPackage ./lib.nix {
      inherit (finalAttrs) src;
      rewindvm = finalAttrs.finalPackage;
    };

    tests.replay = callPackage ./test-replay.nix {
      rewindvm = finalAttrs.finalPackage;
    };

    # guest.init has its own cargoHash.
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "guest.init"
      ];
    };
  };

  meta = {
    description = "Deterministic Linux VMs whose runs can be scrubbed, rewound and forked";
    homepage = "https://rewindvm.dev/";
    changelog = "https://github.com/fzakaria/rewindvm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      fzakaria
      kiara
    ];
    mainProgram = "rewind";
    platforms = [ "x86_64-linux" ];
  };
})
