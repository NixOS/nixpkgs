{
  lib,
  pkgsHostTarget,
  buildPackages,
  fetchFromGitHub,
  jq,
  versionCheckHook,
}:

let
  # Taking pkgsStatic directly makes pkg-config target the build machine in cross builds.
  inherit (pkgsHostTarget) pkgsStatic;
  inherit (pkgsStatic.stdenv) hostPlatform;
in
# The jailer requires a static binary and upstream only ships seccomp filters for musl.
pkgsStatic.rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "firecracker";
  version = "1.19.0";

  src = fetchFromGitHub {
    owner = "firecracker-microvm";
    repo = "firecracker";
    tag = "v${finalAttrs.version}";
    hash = "sha256-l8BO+2YhKeuTTX1NE0wAftTPoUVJtvDZvYKciXyhYRs=";
  };

  cargoHash = "sha256-oweEZVCjFQ51LWX/WNH2z/UkdqjK/wQklIpoLEceGdM=";

  postPatch = ''
    # Build the mock kernel for the target architecture.
    substituteInPlace src/cpu-template-helper/build.rs \
      --replace-fail '"gcc"' "\"$CC\"" \
      --replace-fail 'cfg!(target_arch = "x86_64")' '${lib.boolToString hostPlatform.isx86_64}' \
      --replace-fail 'cfg!(target_arch = "aarch64")' '${lib.boolToString hostPlatform.isAarch64}'

    # musl 1.2.6 uses pwritev2 with one iovec and RWF_NOAPPEND.
    # On older kernels it checks F_GETFL before falling back to pwrite64.
    policy=resources/seccomp/${hostPlatform.rust.rustcTarget}.json
    jq '
      def eq($index; $val): {index: $index, type: "dword", op: "eq", val: $val};
      map_values(if any(.filter[]; .syscall == "pwrite64") then
        .filter += [
          {syscall: "pwritev2", args: [eq(2; 1), eq(5; 32)]},
          {syscall: "fcntl", args: [eq(1; 3)]}
        ]
      else . end)
    ' "$policy" > policy.json
    mv policy.json "$policy"
  '';

  # The build script also links against libseccomp to compile the filters.
  depsBuildBuild = [
    buildPackages.stdenv.cc
    buildPackages.libseccomp
  ];

  nativeBuildInputs = [
    pkgsStatic.buildPackages.pkg-config
    pkgsStatic.buildPackages.rustPlatform.bindgenHook # for userfaultfd-sys
    jq
  ];

  buildInputs = [
    pkgsStatic.aws-lc
    pkgsStatic.libseccomp
  ];

  # The Cargo install hook expects target/ instead of build/cargo_target/
  env.CARGO_TARGET_DIR = "target";

  cargoBuildFlags = [ "--workspace" ];

  # The vmm tests need KVM access.
  cargoTestFlags = [
    "--workspace"
    "--exclude=vmm"
  ];

  checkFlags = [
    # Require KVM or host CPU information
    "--skip=fingerprint::dump::tests::test_read_microcode_version_from_cpuinfo"
    "--skip=fingerprint::dump::tests::test_read_valid_sysfs_file"
    "--skip=template::dump::tests::test_dump"
    "--skip=tests::test_fingerprint_dump_command"
    "--skip=tests::test_template_dump_command"
    "--skip=tests::test_template_verify_command"
    "--skip=utils::tests::test_build_microvm"
    # Require host devices or privileges unavailable in the sandbox
    "--skip=env::tests::test_copy_cache_info"
    "--skip=env::tests::test_dup2"
    "--skip=env::tests::test_mknod_and_own_dev"
    "--skip=env::tests::test_setup_jailed_folder"
    "--skip=env::tests::test_userfaultfd_dev"
    "--skip=env::tests::test_copy_exec_to_chroot"
    "--skip=resource_limits::tests::test_set_resource_limits"
  ];

  postInstall = ''
    install -Dm644 -t "$out/share/doc/firecracker" LICENSE NOTICE THIRD-PARTY
  '';

  # Keep static build dependencies out of the runtime closure.
  postFixup = ''
    rm "$out/nix-support/propagated-build-inputs"
  '';
  outputChecks.out.allowedReferences = [ ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Secure and fast microVMs for serverless computing";
    homepage = "https://firecracker-microvm.github.io/";
    changelog = "https://github.com/firecracker-microvm/firecracker/releases/tag/v${finalAttrs.version}";
    license =
      with lib.licenses;
      AND [
        asl20
        bsd3 # Chromium OS code in the VMM
      ];
    maintainers = with lib.maintainers; [
      iamanaws
      usertam
      thoughtpolice
      qjoly
      techknowlogick
    ];
    mainProgram = "firecracker";
    platforms = lib.platforms.linux;
  };
})
