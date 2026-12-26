{
  lib,
  stdenv,
  callPackage,
  rustPlatform,
  fetchFromGitLab,

  versionCheckHook,
  installShellFiles,
  nix-update-script,

  nixosTests,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "reaction";
  version = "2.7.0";

  src = fetchFromGitLab {
    domain = "framagit.org";
    owner = "ppom";
    repo = "reaction";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W03ehUuzVFBWmUz5HqWwLjSFV8yMU25ZWP5zdCu9hDo=";
  };

  cargoHash = "sha256-xMeypqecqYSugmFxSuaC+ZI55XD90ouwG4IYFhS4RpQ=";

  nativeBuildInputs = [ installShellFiles ];

  # cross compiling for linux target
  buildInputs =
    lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform && stdenv.hostPlatform.isLinux)
      [
        stdenv.cc.libc
        (stdenv.cc.libc.static or null)
      ];

  checkFlags = [
    # Those time-based tests behave poorly in low-resource environments (CI...)
    "--skip=daemon::filter::tests"
    "--skip=treedb::raw::tests::write_then_read_1000"
    "--skip=ip_pattern_matches"
    # flaky and fails in hydra
    "--skip=concepts::config::tests::merge_config_distinct_concurrency"
    # Action environment reset clears PATH, causing bare `env` command lookup to fail in sandbox
    "--skip=concepts::action::tests::action_env"
  ];

  cargoTestFlags = [
    # Skip integration tests for the same reason
    "--lib"
  ];

  postInstall = ''
    installManPage $releaseDir/build/reaction*.1
    installShellCompletion --cmd reaction \
      --bash $releaseDir/build/reaction.bash \
      --fish $releaseDir/build/reaction.fish \
      --zsh $releaseDir/build/_reaction
    mkdir -p $out/share/examples
    install -Dm444 config/example* config/README.md $out/share/examples
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  passthru = {
    inherit (callPackage ./plugins { }) mkReactionPlugin plugins;
    updateScript = nix-update-script { };
    tests = {
      inherit (nixosTests) reaction;
    }
    // finalAttrs.passthru.plugins;
  };

  meta = {
    changelog = "https://framagit.org/ppom/reaction/-/releases/v${finalAttrs.version}";
    description = "Scan logs and take action: an alternative to fail2ban";
    homepage = "https://framagit.org/ppom/reaction";
    license = lib.licenses.agpl3Plus;
    mainProgram = "reaction";
    maintainers = with lib.maintainers; [ ppom ];
    platforms = lib.platforms.unix;
    teams = [ lib.teams.ngi ];
  };
})
