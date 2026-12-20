{
  fetchFromGitHub,
  installShellFiles,
  lib,
  makeWrapper,
  nix-update-script,
  openssh,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "purple-ssh";
  version = "3.38.0";

  __structuredAttrs = true;
  # mockito's tests bind a local socket.
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "erickochen";
    repo = "purple";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nuK14wiYQgoeiM+ma7ALnvUzZpnjcGuv2fZ1doqN178=";
  };

  cargoHash = "sha256-tlCIuawrraqxMbD4LYv8oyrPwCM4dJ82OUgU4s70ql8=";

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
    pkg-config
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ openssl ];

  # nix-darwin's /etc/zshenv replaces PATH, hiding the test's fake docker.
  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export __NIX_DARWIN_SET_ENVIRONMENT_DONE=1
  '';

  preBuild = ''
    unset AWS_LC_SYS_USE_SYSTEM
  '';

  nativeCheckInputs = [
    openssh
    writableTmpDirAsHomeHook
  ];

  checkFlags = [
    # Assumes /bin/sh is not bash: in the sandbox, bash prefixes the wrapped
    # run's error with "line 0:", so it differs from the plain run.
    "--skip=snippet::tests::test_wrap_interactive_runs_plainly_on_other_login_shells"
    # Hardcodes PATH=/usr/bin:/bin:/usr/local/bin and expects ssh there.
    "--skip=a_host_ssh_reports_as_direct_is_answered_on_a_prompt_it_cannot_place"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd purple \
      --bash <($out/bin/purple --completions bash) \
      --fish <($out/bin/purple --completions fish) \
      --zsh <($out/bin/purple --completions zsh)
  '';

  # ssh, scp, ssh-keygen and ssh-add are used for every core action
  postFixup = ''
    wrapProgram $out/bin/purple --suffix PATH : ${lib.makeBinPath [ openssh ]}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal SSH manager and SSH config editor";
    homepage = "https://getpurple.sh";
    license = lib.licenses.mit;
    mainProgram = "purple";
    maintainers = [ lib.maintainers.lukasgierth ];
    platforms = lib.platforms.unix;
  };
})
