{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  pkg-config,
  sqlite,
  xz,
  zstd,
  versionCheckHook,
  cacert,
  cue,
  fish,
  gitMinimal,
  util-linux,
  zsh,
  nix-update-script,
}:

rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cuenv";
  version = "0.94.0";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "cuenv";
    repo = "cuenv";
    tag = finalAttrs.version;
    hash = "sha256-NHiK/3W1H9u5YseyRyzawVILPoHoTd7d+xx7H2hn6+U=";
  };

  cargoHash = "sha256-QOQW6Y5W7fA+g+TfJTMycNCkBaoSDXovEPoNGllMr64=";

  cargoBuildFlags = [ "--package=cuenv" ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    sqlite
    xz
    zstd
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  # Build test binaries with upstream's lightweight `ci` profile (no LTO, no
  # debuginfo) so compiling the workspace test binaries stays fast.
  checkType = "ci";
  env.CARGO_PROFILE_CI_DEBUG = "0";

  # Upstream runs tests with nextest; its process-per-test model avoids
  # ETXTBSY ("Text file busy") races when parallel tests write and exec
  # temporary shell scripts (and isolates process-global state like cwd).
  useNextest = true;

  # nextest's libtest emulation takes `--skip PATTERN`, not `--skip=`
  checkFlags = [
    # Requires network
    "--skip"
    "every_instance_of_the_repository_evaluates"
    # Requires PowerShell (`CUENV_TEST_PWSH`)
    "--skip"
    "powershell_export_keeps_quotes_and_expressions_literal"
    "--skip"
    "powershell_preserves_empty_values_and_rejects_older_versions_before_mutation"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # FSEvents (via `notify::RecommendedWatcher`) does not deliver events in the Darwin sandbox
    "--skip"
    "supervisor::tests::a_watched_change_restarts_only_after_its_rebuild_succeeds"
    "--skip"
    "supervisor::tests::sync_watch_signals_without_respawning"
  ];

  nativeCheckInputs = [
    cacert
    cue
    fish
    gitMinimal
    zsh
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    util-linux
  ];

  preCheck = ''
    export CUENV_EXECUTABLE="$PWD/target/${stdenv.hostPlatform.rust.rustcTargetSpec}/$cargoBuildType/cuenv"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "";
    homepage = "https://github.com/cuenv/cuenv";
    changelog = "https://github.com/cuenv/cuenv/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "cuenv";
  };
})
