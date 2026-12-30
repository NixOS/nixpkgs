{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  git,
  installShellFiles,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "cozypkg";
  version = "1.8.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cozystack";
    repo = "cozystack";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k0c68ierW2BGUvWGVW58K2r6UiWiEQzppSyvjp6TsRo=";
  };

  vendorHash = "sha256-fd0AS/gxcqRJnnEFdfI9Itq3Jp5cqdK+VwD8cYDAaPA=";

  subPackages = [ "cmd/cozypkg" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/cozystack/cozystack/cmd/cozypkg/cmd.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  # Unit tests create throwaway git repos and expect a writable HOME.
  nativeCheckInputs = [
    git
    writableTmpDirAsHomeHook
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd cozypkg \
      --bash <($out/bin/cozypkg completion bash) \
      --fish <($out/bin/cozypkg completion fish) \
      --zsh <($out/bin/cozypkg completion zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI for authoring, publishing, and managing Cozystack marketplace packages";
    homepage = "https://github.com/cozystack/cozystack";
    changelog = "https://github.com/cozystack/cozystack/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ScribblerCoder ];
    mainProgram = "cozypkg";
    platforms = lib.platforms.unix;
  };
})
