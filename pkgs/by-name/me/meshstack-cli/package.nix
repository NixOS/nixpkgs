{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "meshstack-cli";
  version = "0.12.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "meshcloud";
    repo = "meshstack-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TIO3fdUWfc9ZTgCQ7+9X2/fkGjlLelAfgXd5+iofVDQ=";
  };

  vendorHash = "sha256-ysQOO0vh9bzdao70d1QGO9Dh7R9FHYmrTolJ4qjz6mo=";

  # docs/demo is a fake meshStack for the demo recording, not part of the CLI.
  excludedPackages = [ "docs/demo" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/meshcloud/meshstack-cli/cmd/internal.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd meshstack \
      --bash <($out/bin/meshstack completion bash) \
      --fish <($out/bin/meshstack completion fish) \
      --zsh <($out/bin/meshstack completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line interface for meshStack";
    homepage = "https://github.com/meshcloud/meshstack-cli";
    changelog = "https://github.com/meshcloud/meshstack-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      grubmeshi
      henryde
      malhussan
    ];
    mainProgram = "meshstack";
  };
})
