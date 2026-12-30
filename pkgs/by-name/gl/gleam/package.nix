{
  lib,
  rustPlatform,

  fetchFromGitHub,
  git,
  pkg-config,
  aws-lc,
  beamPackages,
  nodejs,
  bun,
  deno,
  versionCheckHook,
  nix-update-script,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gleam";
  version = "1.20.0";

  src = fetchFromGitHub {
    owner = "gleam-lang";
    repo = "gleam";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2NiiWFmmQycEVD0IylFjcbgAUgxeL7OasLwFiMSu7Lo=";
  };

  cargoHash = "sha256-1frEj0Op9bbj/3itDMfEhVzPALjJrf0ZGWirHAsP+c0=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  nativeCheckInputs = [
    # used by several tests
    git

    # erlang runtime is used for integration tests
    beamPackages.erlang

    # js runtimes used for integration tests
    nodejs
    bun
    deno

    writableTmpDirAsHomeHook
  ];

  checkFlags = [
    # These tests make network requests
    "--skip=tests::output::echo_dict"
    "--skip=tests::escript_success_with_dependency"
    "--skip=tests::gleam_docs_build"
    "--skip=tests::publish_default_main"
    "--skip=tests::gleam_run_and_test_inside_newly_created_project"
    "--skip=tests::root_package_is_not_compiled_when_running_a_dependency_module"
    # This test only failed once for me on `aarch64-darwin`.
    # Skipped just in case. More information on the error in the PR for `1.20.0`.
    "--skip=tests::unicode_path"
    # checks files that would be gitignored, but we're not in a git repo
    "--skip=tests::all_files_have_copyright_notice"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Statically typed language for the Erlang VM and JavaScript";
    mainProgram = "gleam";
    homepage = "https://gleam.run/";
    changelog = "https://github.com/gleam-lang/gleam/blob/v${finalAttrs.version}/changelog/v${lib.versions.majorMinor finalAttrs.version}.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      philtaken
      llakala
      ginkogruen
    ];
    teams = [ lib.teams.beam ];
  };
})
