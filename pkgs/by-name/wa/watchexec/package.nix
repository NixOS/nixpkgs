{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "watchexec";
  version = "2.10.0";

  src = fetchFromGitHub {
    owner = "watchexec";
    repo = "watchexec";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gaFi5j5UmJzkNNR06yv9VAh1QPPsKTPXJhra8T1wgJ4=";
  };

  cargoHash = "sha256-mHzXhrJ0s62/CD/+XMmsczNN20X89oUEiQoxuKOy2Fg=";

  nativeBuildInputs = [ installShellFiles ];

  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    NIX_LDFLAGS = toString [
      "-framework"
      "AppKit"
    ];
  };

  checkFlags =
    let
      # these fail on darwin as of watchexec 2.10.0
      skip = lib.optionals stdenv.hostPlatform.isDarwin [
        "sources::fs::backend::tests::native_batch_watches_the_paths_around_a_missing_one"
        "sources::fs::tests::initial_paths_are_reported_once_before_readiness"
        "sources::fs::tests::initial_snapshot_precedes_prequeued_ordinary_delivery"
      ];
    in
    map (test: lib.escapeShellArg "--skip=${test}") skip;

  postPatch = ''
    rm .cargo/config.toml
  '';

  # Note: `completions/elvish` is also available.
  #       Remember to check/pkgs/by-name/in/installShellFiles/setup-hook.sh from
  #       time to time to see if installShellCompletion added elvish support.
  postInstall = ''
    installManPage doc/watchexec.1
    installShellCompletion --cmd watchexec \
      --bash completions/bash \
      --fish completions/fish \
      --nushell completions/nu \
      --powershell completions/powershell \
      --zsh completions/zsh
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v(.+)"
    ];
  };

  meta = {
    description = "Executes commands in response to file modifications";
    homepage = "https://watchexec.github.io/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      michalrus
      prince213
    ];
    mainProgram = "watchexec";
  };
})
