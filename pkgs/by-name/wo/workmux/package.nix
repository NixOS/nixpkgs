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
  nixosTests,
  runCommand,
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

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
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

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (nixosTests) workmux;
      worktree-lifecycle =
        runCommand "workmux-test-worktree-lifecycle"
          {
            nativeBuildInputs = [
              finalAttrs.finalPackage
              gitMinimal
              # workmux writes a log file under $HOME on startup.
              writableTmpDirAsHomeHook
            ];
          }
          ''
            git init -q -b main repo
            cd repo
            git -c user.name=nix -c user.email=nix@localhost commit -q --allow-empty -m init

            workmux add --headless feature
            wt=$(workmux path feature)
            test -d "$wt"
            git -C "$wt" rev-parse --abbrev-ref HEAD | grep -qx feature
            git worktree list --porcelain | grep -qx 'branch refs/heads/feature'

            workmux remove -f feature
            test ! -e "$wt"
            if git rev-parse --verify -q refs/heads/feature; then exit 1; fi

            touch $out
          '';
    };
  };

  meta = {
    description = "Git worktrees + tmux windows for zero-friction parallel dev";
    homepage = "https://github.com/raine/workmux";
    changelog = "https://github.com/raine/workmux/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "workmux";
    maintainers = with lib.maintainers; [
      sei40kr
      _1Jo1
    ];
    platforms = lib.platforms.unix;
  };
})
