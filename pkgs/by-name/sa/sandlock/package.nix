{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sandlock";
  version = "0.9.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "multikernel";
    repo = "sandlock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-il0oFTItN0kg2jEXmtPJtejwWfoBMX6o2xXmXCljgEI=";
  };

  cargoHash = "sha256-ghHVqLeqROKe6WQCdXa875gpS9U5aKogdq8PD9GZA5U=";

  # Integration tests launch real sandboxes, which need Landlock and seccomp
  # user notification that the build sandbox does not provide.
  cargoTestFlags = [ "--lib" ];

  nativeCheckInputs = [ cacert ];

  checkFlags = [
    # Spawn /bin/sleep, which the build sandbox lacks
    "--skip=freeze::tests::freeze_sandbox_includes_peer_process"
    "--skip=freeze::tests::freeze_sandbox_tolerates_thread_tids_in_index"
    # Query sock_diag, which the build sandbox does not answer
    "--skip=procfs::sock_diag::tests::kernel_dumps_match_descriptor_cookies_for_all_tables"
    "--skip=procfs::sock_diag::tests::kernel_dump_retains_owned_sockets_across_multiple_datagrams"
    # Claims 40000 names, past the build sandbox resource limits
    "--skip=control::ownership::tests::catalog_grows_past_31000_and_reuses_indexed_reservations"
  ];

  postInstall = ''
    rm -f $out/lib/*.a
    install -Dm644 crates/sandlock-ffi/include/sandlock.h -t $out/include
    mkdir -p $out/lib/pkgconfig
    substitute go/sandlock.pc.in $out/lib/pkgconfig/sandlock.pc \
      --replace-fail @PREFIX@ $out \
      --replace-fail @LIBDIR@ $out/lib \
      --replace-fail @VERSION@ ${finalAttrs.version}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Unprivileged lightweight process sandbox using Landlock and seccomp";
    homepage = "https://github.com/multikernel/sandlock";
    changelog = "https://github.com/multikernel/sandlock/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ congwang-mk ];
    mainProgram = "sandlock";
    platforms = lib.platforms.linux;
  };
})
