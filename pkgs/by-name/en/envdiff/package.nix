{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  installShellFiles,
  installAgentSkills,
}:

buildGoModule (finalAttrs: {
  pname = "envdiff";
  version = "1.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "GBerghoff";
    repo = "envdiff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qCqINti4fzChHbJY3AtjYaOJEOEJiLBCzTnSqoAb53g=";
  };

  vendorHash = "sha256-PbfqBThOKDTsfU/mAPWbp10Vspzn5wLsU2YkMKFi19Q=";

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Shells out to `sysctl` (/usr/sbin) which is not available in the sandbox:
    # MemoryGB should be positive
    "-skip=^TestSystemCollector_Collect$"
  ];

  nativeBuildInputs = [
    installShellFiles
    installAgentSkills
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd envdiff \
      --bash <($out/bin/envdiff completion bash) \
      --fish <($out/bin/envdiff completion fish) \
      --zsh <($out/bin/envdiff completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cli tool to snapshot and diff environments - helping find the differences that matter";
    homepage = "https://github.com/GBerghoff/envdiff";
    changelog = "https://github.com/GBerghoff/envdiff/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "envdiff";
  };
})
