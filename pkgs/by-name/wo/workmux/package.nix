{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  gitMinimal,
  installAgentSkills,
  installShellFiles,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "workmux";
  version = "0.1.284";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "raine";
    repo = "workmux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UHfMPyxXVB+aSwKiQ6LJnW+giXKaXpDAounPlXlfE6g=";
  };

  cargoHash = "sha256-sDWqtgvjedaqn1trzfmrT5rmL7EUXG9d6XNeDi0p7YY=";

  nativeBuildInputs = [
    installAgentSkills
    installShellFiles
    writableTmpDirAsHomeHook
  ];

  nativeCheckInputs = [ gitMinimal ];

  checkFlags = [
    # Sandbox RPC, network proxy and port tests bind Unix/TCP sockets, which
    # the Nix build sandbox on Darwin doesn't permit.
    "--skip=sandbox::network_proxy::tests"
    "--skip=sandbox::rpc::tests"
    "--skip=command::close::tests::sandbox_guest_close_sends_rpc_request"
    "--skip=remote::credentials::tests::busy_ports_are_detected"
    # File system watches fail to register in the Nix build sandbox on Darwin.
    "--skip=command::sidebar::daemon::workers::tests::git_watch_churn_delivers_events_and_stops"
    "--skip=command::sidebar::daemon::workers::tests::positive_root_cache_rediscovers_nested_repository"
    "--skip=command::sidebar::daemon::workers::tests::project_config_watcher_recovers_registration_and_directory_replacement"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd workmux \
      --bash <($out/bin/workmux completions bash) \
      --fish <($out/bin/workmux completions fish) \
      --zsh <($out/bin/workmux completions zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  # workmux writes a log file under $HOME on startup; pass HOME (set by
  # writableTmpDirAsHomeHook) through versionCheckHook's env-stripping subshell.
  versionCheckKeepEnvironment = [ "HOME" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Git worktrees + tmux windows for zero-friction parallel dev";
    homepage = "https://github.com/raine/workmux";
    changelog = "https://github.com/raine/workmux/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "workmux";
    maintainers = with lib.maintainers; [ sei40kr ];
    platforms = lib.platforms.unix;
  };
})
