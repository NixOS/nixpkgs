{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchpatch2,
  versionCheckHook,
  stdenv,
  installShellFiles,
  writableTmpDirAsHomeHook,
  lsof,
  pkg-config,
  sqlite,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cc-switch-cli";
  version = "5.11.4";

  src = fetchFromGitHub {
    owner = "SaladDay";
    repo = "cc-switch-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qrkvHhvKLQVkCfcwsHr/IPPXL9Jp7fFjR6oel65K/Do=";
  };

  sourceRoot = "${finalAttrs.src.name}/src-tauri";

  cargoHash = "sha256-2shi1FVCTmVY/9oJuXWj9QX/ATGG9Fs4T1TmNLMgb8o=";

  patches = [
    # fixes a flaky test: daily_model_buckets_match_usage_detail_source_and_ignore_rollups
    (fetchpatch2 {
      # https://github.com/SaladDay/cc-switch-cli/pull/611 (not yet merged)
      name = "cc-switch-cli-anchor-usage-bucket-rows-to-local-day-boundaries.patch";
      url = "https://github.com/SaladDay/cc-switch-cli/commit/85656940f59998adfcc334c4f574a49a0708a119.patch?full_index=1";
      relative = "src-tauri";
      hash = "sha256-izmIyb0nlP6V6+t7rwyJ1k4cn5fFujXhP9ArUgK/Nv0=";
    })

    # fixes init_rejects_unsafe_config_dir, which fails on any macOS (/tmp is a symlink)
    (fetchpatch2 {
      # https://github.com/SaladDay/cc-switch-cli/pull/632 (not yet merged)
      name = "cc-switch-cli-report-macos-symlinked-system-dirs.patch";
      url = "https://github.com/SaladDay/cc-switch-cli/commit/cffefd063bbf2e91edb72fef4ac88dd2cbca6edd.patch?full_index=1";
      relative = "src-tauri";
      hash = "sha256-rL3uzSbQOLOYt00JZSkr2NUyqF38XRKFCeb2DZXRuaI=";
    })

    # fixes the two chflags-based tests, which fail in the darwin nix sandbox (/usr/bin is not mounted)
    (fetchpatch2 {
      # https://github.com/SaladDay/cc-switch-cli/pull/631 (not yet merged)
      name = "cc-switch-cli-set-immutable-flag-with-chflags.patch";
      url = "https://github.com/SaladDay/cc-switch-cli/commit/a143fb1a949786f77826e888534cf287f08bad51.patch?full_index=1";
      relative = "src-tauri";
      hash = "sha256-46FooC7A50RN9Q8RgtVlc0/KPHbhgif72j5ISbVvLhg=";
    })
  ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    sqlite
    zstd
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd cc-switch \
      --bash <($out/bin/cc-switch completions bash) \
      --fish <($out/bin/cc-switch completions fish) \
      --zsh <($out/bin/cc-switch completions zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  nativeCheckInputs = [
    writableTmpDirAsHomeHook # needs $HOME for many tests
    lsof # used in some tests
  ];

  # upstream defines a highly optimized release profile.
  # tests do not need the slow release build.
  checkType = "debug";

  # upstream runs tests single-threaded to prevent io race.
  dontUseCargoParallelTests = true;

  # needed for many tests in darwin's sandbox
  __darwinAllowLocalNetworking = true;

  cargoTestFlags = [
    # easier to diagnose test failures:
    "--no-fail-fast"

    # match the test targets run by upstream's CI:
    # https://github.com/SaladDay/cc-switch-cli/blob/main/.github/workflows/rust-ci.yml
    "--lib"
    "--bin=cc-switch"
    "--test=proxy_claude_forwarder_alignment"
    "--test=proxy_daemon"
    "--test=proxy_database"
  ];

  checkFlags = [
    # flaky: many database locks during tests make this slow and fail:
    "--skip=locked_main_database_degrades_within_the_overlay_busy_budget"

    # sandbox: access /bin/cat, not available in the nix sandbox
    "--skip=clipboard_command_writes_text_to_stdin_and_waits_for_success"

    # flaky: concurrency bug depends on the builder cores
    "--skip=parser_results_are_delivered_in_completion_order"
  ];

  meta = {
    description = "Cross-platform CLI management tool for Claude Code, Codex, Gemini, and OpenCode";
    homepage = "https://github.com/SaladDay/cc-switch-cli";
    changelog = "https://github.com/SaladDay/cc-switch-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      bryango
      yiyu
    ];
    mainProgram = "cc-switch";
    platforms = lib.platforms.unix;
  };
})
