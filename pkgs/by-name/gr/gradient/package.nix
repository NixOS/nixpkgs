{
  lib,
  aws-lc,
  callPackage,
  e2fsprogs,
  fetchFromGitHub,
  fetchpatch2,
  gitMinimal,
  libgit2,
  libssh2,
  openssl,
  pkg-config,
  postgresql_18,
  postgresqlTestHook,
  protobuf,
  rustPlatform,
  sqlite,
  xz,
  zlib,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gradient";
  version = "2.1.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "wavelens";
    repo = "gradient";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qzLQKFOcMR9WzpyHwIJz9Z+6qc26JgRTAdTfjuXdHWs=";
  };

  sourceRoot = "${finalAttrs.src.name}/backend";

  # Remove with the next release.
  cargoPatches = [
    (fetchpatch2 {
      url = "https://github.com/wavelens/gradient/commit/f76d4792a52b16bb868e05d2b56f8d17332c45ea.patch?full_index=1";
      relative = "backend";
      hash = "sha256-IczbqgOi80HVgY3zjfJFu/mN4die4yvY/Y5oyewLRwY=";
    })
  ];

  cargoHash = "sha256-p0Xlfy/tdpNtN3Rdduc8Q8BL1z6Vhs5sqU/wxjbNxzk=";

  nativeBuildInputs = [
    pkg-config
    protobuf
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    finalAttrs.passthru.nix
    aws-lc
    gitMinimal
    libgit2
    libssh2
    openssl
    sqlite
    xz
    zlib
    zstd
  ];

  useNextest = true;
  checkFeatures = [ "gradient-daemon/mock" ];
  nativeCheckInputs = [
    e2fsprogs
    gitMinimal
    postgresql_18
    postgresqlTestHook
  ];

  postgresqlTestUserOptions = "LOGIN CREATEDB";
  postgresqlExtraSettings = ''
    fsync = off
    max_connections = 500
  '';

  # These tests need extra setup or depend on the clock.
  cargoTestFlags = [
    "--filterset"
    "not (${
      lib.concatMapStringsSep " | " (test: "test(${test})") [
        "fakes::store_fixture::tests::"
        "test_eval_closure_walk_empty_store"
        "the_evaluators_are_released_before_the_closure_walk"
        "pushes_batch_closure_before_reporting_it"
        "a_known_dependency_is_neither_reported_nor_walked"
        "test_eval_aborts_when_signal_set_before_start"
        "abort_interrupts_a_running_nix_evaluation"
        "test_eval_dependencies_match_fixture"
        "a_root_is_walked_while_discovery_still_runs"
        "the_evaluators_are_released_once_discovery_ends"
        "attributes_on_a_derivation_yield_entry_points"
        "only_the_root_carries_its_licenses"
        "test_random_action_sequences_on_random_derivation_graphs_preserve_scheduler_invariants_and_finish_evaluation"
        "sums_rollup_rows_per_label_and_bucket_for_requested_metric_and_granularity_within_window"
        # Tests can pass only with libgit2 behavior before 1.9.8. Remove in next release.
        "a_symlink_copy_with_mode_lines_is_refused_and_without_mode_lines_yields_the_link_target_as_a_regular_file"
        "a_symlink_edit_without_mode_lines_yields_only_the_literal_patch_text"
      ]
    })"
  ];

  passthru = {
    nix = callPackage ./nix.nix { inherit (finalAttrs) src; };
  };

  meta = {
    description = "Nix-CI for Teams";
    homepage = "https://github.com/wavelens/gradient";
    changelog = "https://github.com/wavelens/gradient/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ derdennisop ];
    platforms = lib.platforms.linux;
    mainProgram = "gradient-server";
  };
})
