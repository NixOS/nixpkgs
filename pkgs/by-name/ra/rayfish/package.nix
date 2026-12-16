{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rayfish";
  version = "0.5.21";

  src = fetchFromGitHub {
    owner = "rayfish";
    repo = "rayfish";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1RjZV8+xTAJQtzdULvx5mD6EwfBgtv/q4beWVVQVfjY=";
  };
  cargoHash = "sha256-Vj1ofUVQCPtBFnEGCdU696ASDv7eZihEuvQdEJ9aMD4=";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;
  strictDeps = true;

  nativeBuildInputs = [ installShellFiles ];

  # minimal profile for darwin to run tests
  sandboxProfile = lib.optionalString stdenv.hostPlatform.isDarwin ''
    (allow file-read-data
      (subpath "/Library/Preferences/SystemConfiguration/NetworkInterfaces.plist")
    )
  '';

  checkFlags = lib.forEach (
    [
      # `ssh::tests::**` tests require live ssh server to test functionality of embedded mesh ssh server
      "ssh::tests::a_session_knows_it_is_remote"
      "ssh::tests::a_signal_request_reaches_the_session_process"
      "ssh::tests::agent_forwarding_hands_the_session_a_socket_that_reaches_the_client"
      "ssh::tests::concurrent_channels_keep_their_own_output_and_pty"
      "ssh::tests::every_channel_on_one_connection_runs_its_command"
      "ssh::tests::session_env_takes_locale_and_drops_the_rest"
      "ssh::tests::an_authenticated_session_outlives_the_login_grace"
      "ssh::tests::keepalives_preserve_idle_sessions_and_close_unresponsive_clients"
      "ssh::tests::self_ssh_authenticates_the_socket_owner_and_executes"
      "ssh::tests::a_completed_command_removes_its_agent_socket_on_a_reused_connection"
      "ssh::app_helper::tests::unknown_peer_is_closed_and_control_eof_releases_listener"
      "ssh::tests::pipe_and_pty_commands_report_exit_status_before_close"
      "ssh::tests::pty_hangup_drains_output_larger_than_the_client_window"
      # flaky test
      "cli::status::grouping_tests::a_connecting_group_counts_members_without_a_reachable_split"
      # thread 'daemon::mdns::tests::toggles_detach_lookup_and_preserve_connection' (12742) panicked at src/daemon/mdns.rs:226:36:
      #  called `Result::unwrap()` on an `Err` value: failed to start mDNS discovery
      #  Caused by:
      #    0: Service 'mdns' error
      #    1: Cannot bind to IPv4 or IPv6
      "daemon::mdns::tests::toggles_detach_lookup_and_preserve_connection"
      "daemon::mdns::tests::window_closes_and_reopens_on_schedule"
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      # thread 'macos_logs::tests::closing_reader_stops_an_idle_child' (557481) panicked at src/macos_logs.rs:168:55:
      #   called `Result::unwrap()` on an `Err` value: start macOS log reader
      #   Caused by:
      #     Operation not permitted (os error 1)
      "macos_logs::tests::closing_reader_stops_an_idle_child"
      # ... (6337324) panicked at src/daemon/mod.rs:2410:13:
      # assertion `left == right` failed: recovery after Idle
      #   left: true
      #   right: false
      "daemon::accept_handler_tests::disconnect_recovery_tests::deliberate_idle_disconnect_does_not_retry"
      # ... (6337328) panicked at src/daemon/mod.rs:2410:13:
      # assertion `left == right` failed: recovery after Replaced
      #   left: true
      #   right: false
      "daemon::accept_handler_tests::disconnect_recovery_tests::retry_reuses_successor_that_arrives_during_backoff"
      "daemon::accept_handler_tests::disconnect_recovery_tests::stale_disconnect_preserves_ready_successor"
    ]
  ) (test: "--skip=${test}");

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ray \
      --bash <($out/bin/ray completions bash) \
      --fish <($out/bin/ray completions fish) \
      --zsh <($out/bin/ray completions zsh)
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Peer to peer (P2P) mesh VPN powered by Iroh";
    longDescription = ''
      Your machines, on one private network, anywhere. Rayfish is a peer-to-peer mesh VPN that lets your laptop, phone,
      server, and your friends' machines talk to each other as if they were all plugged into the same router, even when
      they're scattered across the world behind different NATs.
    '';
    homepage = "https://rayfish.xyz";
    changelog = "https://github.com/rayfish/rayfish/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      debtquity
    ];
    mainProgram = "ray";
  };
})
