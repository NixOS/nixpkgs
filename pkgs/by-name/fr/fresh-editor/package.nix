{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  gzip,
  makeBinaryWrapper,
  pkg-config,
  openssl,
  oniguruma,
  gitMinimal,
  python3,
  util-linux,
  nix-update-script,
  writableTmpDirAsHomeHook,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fresh";
  version = "0.5.13";

  src = fetchFromGitHub {
    owner = "sinelaw";
    repo = "fresh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-j0V32EqIxgDzud5u+asnkXgHiwFFxSR8APidYSnzzAk=";
  };

  cargoHash = "sha256-ZdjcRB4oiOuCE7hyf/1LeEebXoS2RHNGo9F1G21Bm2c=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    gzip
    makeBinaryWrapper
    pkg-config
  ];

  nativeCheckInputs = [
    python3
    gitMinimal
    util-linux
    writableTmpDirAsHomeHook
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    openssl
    oniguruma
  ];

  preBuild = ''
    mkdir -p $out/share/fresh-editor/plugins/
  '';

  postInstall = ''
    wrapProgram $out/bin/${finalAttrs.meta.mainProgram} \
      --add-flags "--no-upgrade-check" \
      --prefix PATH : ${lib.makeBinPath [ python3 ]}
  '';

  # Tests create a local http server to check update functionality
  __darwinAllowLocalNetworking = true;

  # writableTmpDirAsHomeHook sets HOME=/build/.home, which is inside the default
  # TMPDIR (/build); durable_staging_is_not_under_the_temp_directory needs the
  # cache under HOME to be outside TMPDIR, this moves it
  preCheck = ''
    export TMPDIR=$(mktemp -d)
  '';

  checkFlags = [
    # Due to issues with incorrect import paths with the actual app, I have disabled the checks below. Need to report upstream.
    "--skip=e2e::"
    "--skip=services::plugins::embedded::tests::test_extract_plugins"
    "--skip=services::plugins::embedded::tests::every_embedded_plugin_is_precompiled"
    "--skip=services::plugins::embedded::tests::embedded_plugins_load_without_typescript"
    # require network access
    "--skip=services::release_checker::tests::the_release_feed_override_is_shared_by_check_and_update"
    # flaky: https://github.com/NixOS/nixpkgs/pull/585026#issuecomment-6741147524
    "--skip=services::release_checker::tests::test_update_checker"
    # spawn programs through a PTY, which cannot find `sh` in the sandbox
    "--skip=services::terminal::capture::tests::"
    "--skip=services::terminal::manager::tests::wrapper_program_on_the_process_path_only_is_spawned"
    "--skip=workspace_server::host::images::tests::a_captured_image_is_one_png_of_its_cells"
    # uses a bash script; /usr/bin/env does not exist in the sandbox
    "--skip=services::remote::spawner::tests::ssh_launcher_carries_multiline_values_to_the_shell"
    # flaky: timing-dependent crash-recovery check
    "--skip=services::recovery::tests::crash_during_an_in_place_write_keeps_the_unsaved_work"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # moving files to the trash runs osascript (Finder), unavailable in the darwin sandbox
    "--skip=workspace_server::host::root::tests::file_operations"
    "--skip=workspace_server::host::workspace::tests::language_servers_hear_of_the_files_the_workspace_changes"
    "--skip=workspace_server::host::workspace::tests::open_documents_follow_a_rename_and_survive_a_delete"
  ];
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];
  # cfg(debug_assertions) is not set for release builds, so we need to run tests in debug mode to get the assertions enabled.
  checkType = "debug";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal based IDE & text editor: easy, powerful and fast";
    homepage = "https://getfresh.dev";
    changelog = "https://github.com/sinelaw/fresh/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      chillcicada
      dwt
      randoneering
      sinelaw
    ];
    mainProgram = "fresh";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
