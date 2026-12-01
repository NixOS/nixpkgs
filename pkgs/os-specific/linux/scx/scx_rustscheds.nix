{
  lib,
  stdenv,
  rust,
  symlinkJoin,
  makeRustPlatform,
  bpf-linker,
  pkg-config,
  installShellFiles,
  elfutils,
  zlib,
  fetchFromGitHub,
  fetchpatch2,
  protobuf,
  nix-update-script,
  nixosTests,
  openssl,
}:
let
  rustPackages = rust.packages.stable;
  inherit (rustPackages.rustc) llvmPackages;
  inherit (rustPackages.rustPlatform) rustLibSrc;
  sysroot = symlinkJoin {
    name = "rustc-sysroot-with-lib-src";
    paths = [ rustPackages.rustc-unwrapped ];
    postBuild = ''
      mkdir -p $out/lib/rustlib/src/rust
      ln -s ${rustLibSrc} $out/lib/rustlib/src/rust/library
    '';
  };
  rustcWithLibSrc = rustPackages.rustc.override {
    inherit sysroot;
  };
  rustPlatform = makeRustPlatform {
    rustc = rustcWithLibSrc;
    inherit (rustPackages) cargo;
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "scx_rustscheds";
  version = "1.1.5";

  src = fetchFromGitHub {
    owner = "sched-ext";
    repo = "scx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7UkjIKpuyqcCiS7lU0QedsmUdfmffrdISrH+a9YYNVk=";
  };

  cargoHash = "sha256-ewOWDef+YKKbGBdImQUIpIm918T5hz2VCPAiCL0mLZ4=";

  # remove next release
  patches = [
    (fetchpatch2 {
      name = "refresh_rust_bpf_lockfiles.patch";
      url = "https://github.com/sched-ext/scx/commit/bb91c83b0e4be49961ffe970a0874f18ff21cecb.patch?full_index=1";
      hash = "sha256-fUVx2pDCaUpmtTFGjIYtu5nnXkrbBgqTUiny6r2E150=";
    })
  ];

  nativeBuildInputs = [
    pkg-config
    installShellFiles
    rustPlatform.bindgenHook
    protobuf
    bpf-linker
    llvmPackages.bintools-unwrapped
  ];

  buildInputs = [
    elfutils
    zlib
    openssl
  ];

  env = {
    BPF_CLANG = lib.getExe llvmPackages.clang-unwrapped;
    # fatal error: 'errno.h' file not found
    BPF_EXTRA_CFLAGS_PRE_INCL = "-idirafter ${lib.getInclude stdenv.cc.libc}/include";
    EXPECTED_SCHEDULERS = lib.concatStringsSep " " finalAttrs.passthru.schedulers;
    NIX_RUSTFLAGS = lib.concatStringsSep " " [
      "--remap-path-prefix=${sysroot}=/rustc"
      "--remap-path-prefix=${rustLibSrc}=/rustc/lib/rustlib/src/rust/library"
    ];
  };

  # most of the tests rely on system CPU topology info,
  # which is not available in the sandbox
  doCheck = false;

  # required for rebuilding std for rust eBPF schedulers
  postPatch = ''
    for crate in ${rustPlatform.rustLibVendorSrc}/*; do
      name=$(basename "$crate")
      [ -e "$cargoDepsCopy/source-registry-0/$name" ] ||
        ln -s "$crate" "$cargoDepsCopy/source-registry-0/$name"
    done
  '';

  postInstall = ''
    # we don't need these
    rm $out/bin/{scx_arena_*selftests,vmlinux_docify,xtask}
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd scxtop \
      --bash <($out/bin/scxtop generate-completions --shell bash) \
      --fish <($out/bin/scxtop generate-completions --shell fish) \
      --zsh <($out/bin/scxtop generate-completions --shell zsh)
    for sched in scx_flow scx_mlfq; do
      installShellCompletion --cmd "$sched" \
        --bash <("$out/bin/$sched" --completions bash) \
        --fish <("$out/bin/$sched" --completions fish) \
        --zsh <("$out/bin/$sched" --completions zsh)
    done
  '';

  __structuredAttrs = true;

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    pushd $out/bin
    found=(scx_*)
    if [[ "''${found[@]}" != "''${EXPECTED_SCHEDULERS[@]}" ]]; then
      echo "List of available schedulers changed, expected: ''${EXPECTED_SCHEDULERS[@]}, found: ''${found[@]}"
      exit 1
    fi
    popd

    runHook postInstallCheck
  '';

  passthru.tests.basic = nixosTests.scx-loader;
  passthru.updateScript = nix-update-script { };
  passthru.schedulers = [
    "scx_beerland"
    "scx_bpfland"
    "scx_cake"
    "scx_chaos"
    "scx_characterize" # tool
    "scx_cosmos"
    "scx_eevdf"
    "scx_flash"
    "scx_flow"
    "scx_forge"
    "scx_lavd"
    "scx_layered"
    "scx_mavd"
    "scx_mitosis"
    "scx_mlfq"
    "scx_nitosis"
    "scx_p2dq"
    "scx_panda"
    "scx_pandemonium"
    "scx_rburst"
    "scx_reevdf"
    "scx_rlocal"
    "scx_rusty"
    "scx_rvtime"
    "scx_tickless"
  ];

  meta = {
    description = "Sched-ext Rust userspace schedulers";
    longDescription = ''
      This includes Rust based schedulers such as
      scx_bpfland, scx_lavd, scx_layered.

      ::: {.note}
      Sched-ext schedulers are only available on kernels version 6.12 or later.
      It is recommended to use the latest kernel for the best compatibility.
      :::
    '';

    homepage = "https://github.com/sched-ext/scx/tree/main/scheds/rust";
    changelog = "https://github.com/sched-ext/scx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      johnrtitor
      Gliczy
    ];
  };
})
