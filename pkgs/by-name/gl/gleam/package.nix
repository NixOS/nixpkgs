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
  version = "1.20.0-rc1";

  src = fetchFromGitHub {
    owner = "gleam-lang";
    repo = "gleam";
    tag = "v${finalAttrs.version}";
    hash = "sha256-94GKL60utd9qOctd/yq2/SpuZH4Onju0BU1z7AGFufw=";
  };

  cargoHash = "sha256-kdVEZM03rXF7bAznw44eGWFg7Quh/ViugTRh2+IWa/w=";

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
