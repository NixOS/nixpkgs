{
  fetchFromGitHub,
  gh,
  git,
  glab,
  lib,
  makeWrapper,
  nix-update-script,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "glab-tui";
  version = "0.10.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rcieri";
    repo = "glab-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9NwXVgQi2gNMac9qxcXg2bt1JXi83Xr6lHBUz5A5f7w=";
  };

  cargoHash = "sha256-r8L4i2ZHhaktPHVWE0VWWUNmzXJ2M7fOLwdAYJkKd5w=";

  nativeBuildInputs = [
    makeWrapper
  ];

  nativeCheckInputs = [
    git
  ];

  postInstall = ''
    wrapProgram $out/bin/glab-tui \
      --prefix PATH : ${
        lib.makeBinPath [
          glab
          gh
        ]
      }
  '';

  checkFlags = [
    /*
      These tests (https://github.com/rcieri/glab-tui/blob/main/tests/e2e/pagination.rs) are a bit flaky and non critical :
      1. They relly on a mock glab and gh, which for some reason does not work well with nix sandbox, building process and environment.
      2. They address pagination issue (ex: Is there the correct number of issues shown on each glab-tui page?). It is unlikely that pagination will fail only on nixos build and not in CI and other distribution packages.
      3. In the case they do fail, it's not a big deal that glab-tui shows 101 or 99 issues on the first page instead of 100.
    */
    "--skip=pagination::test_pagination_custom_per_endpoint"
    "--skip=pagination::test_pagination_empty_response"
    "--skip=pagination::test_pagination_fallback_invalid"
    "--skip=pagination::test_pagination_large_limit"
    "--skip=pagination::test_pagination_max_bounds"
    "--skip=pagination::test_pagination_negative"
    "--skip=pagination::test_pagination_normal_limit"
    "--skip=pagination::test_pagination_single_item"
    "--skip=pagination::test_pagination_small_limit"
    "--skip=pagination::test_pagination_zero"
    # Tests that require network access, a writable HOME, or git/sh subprocesses unavailable in the Nix sandbox
    "--skip=backend::gh::tests::local_pr_diff_fetches_missing_commits_without_touching_the_clone"
    "--skip=backend::logged_command::tests::rerun_of_a_failing_call_reports_its_stderr"
    "--skip=backend::logged_command::tests::rerun_of_a_large_output_keeps_the_logged_prefix_and_marks_it_truncated"
    "--skip=backend::logged_command::tests::rerun_replays_arguments_and_stdin_and_records_the_output"
    "--skip=handlers::overlays::selector::tests::switching_repository_marks_cached_branches_and_environments_restored"
    "--skip=handlers::overlays::selector::tests::switching_repository_onto_a_cached_branches_tab_shows_it_without_loading"
    "--skip=utils::cache::tests::test_get_available_groups_derives_from_cache_repos"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal user interface for GitLab/GitHub.";
    homepage = "https://github.com/rcieri/glab-tui";
    changelog = "https://github.com/rcieri/glab-tui/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "glab-tui";
    maintainers = with lib.maintainers; [ tomasrivera ];
  };
})
