{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "ysort";
  version = "1.2.7";

  src = fetchFromGitHub {
    owner = "DrackThor";
    repo = "ysort";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5SxyIux25GVrfVwpeDi7IZRNt3NbDPkrrhrSFsbI/Xc=";
  };

  vendorHash = "sha256-6B9O6ho4COpJy4HlkzQ0lk+ieezRO3xg9LyLHzoxYzc=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/drackthor/ysort/internal/version.BuildVersion=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ysort \
      --bash <($out/bin/ysort completion bash) \
      --fish <($out/bin/ysort completion fish) \
      --zsh <($out/bin/ysort completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Sort YAML files alphabetically by key while preserving structure and comments";
    homepage = "https://github.com/DrackThor/ysort";
    changelog = "https://github.com/DrackThor/ysort/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drackthor ];
    mainProgram = "ysort";
  };
})
