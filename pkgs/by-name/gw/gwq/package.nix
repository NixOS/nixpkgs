{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  installShellFiles,
  makeWrapper,
  tmux,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "gwq";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "d-kuro";
    repo = "gwq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d6wr8FvUDfJDE0wsM6bM7AG0KAz9XO5u3dFZYZMFwQ8=";
  };

  vendorHash = "sha256-vohsfS3P15c6RpBPvQQ7y8ulHa5QfBkd9rK7jEtIOis=";

  subPackages = [ "cmd/gwq" ];

  __structuredAttrs = true;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/d-kuro/gwq/internal/cmd.version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  postInstall = ''
    wrapProgram $out/bin/gwq \
      --prefix PATH : ${
        lib.makeBinPath [
          gitMinimal
          tmux
        ]
      }
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd gwq \
      --bash <($out/bin/gwq completion bash) \
      --fish <($out/bin/gwq completion fish) \
      --zsh <($out/bin/gwq completion zsh)
  '';

  doInstallCheck = true;

  meta = {
    description = "Git worktree manager with fuzzy finder interface";
    homepage = "https://github.com/d-kuro/gwq";
    changelog = "https://github.com/d-kuro/gwq/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "gwq";
    maintainers = with lib.maintainers; [ ojii3 ];
    platforms = lib.platforms.unix;
  };
})
