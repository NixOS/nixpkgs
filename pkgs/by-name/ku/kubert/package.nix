{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "kubert";
  version = "0.8.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "idebeijer";
    repo = "kubert";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3FrHpAU5qRZWsnyHm4yD9p64MntQ6YfCQ1UfOnCiUlc=";
  };

  vendorHash = "sha256-SJneLIyrsxkgoCAwuX4LhfB73HUx/fy166TV8k8WTPE=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/idebeijer/kubert/pkg/versions.Version=${finalAttrs.version}"
    "-X github.com/idebeijer/kubert/pkg/versions.BuiltBy=nixpkgs"
  ];

  nativeBuildInputs = [
    installShellFiles
    writableTmpDirAsHomeHook
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd kubert \
      --bash <($out/bin/kubert completion bash) \
      --zsh <($out/bin/kubert completion zsh) \
      --fish <($out/bin/kubert completion fish)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  versionCheckKeepEnvironment = [ "HOME" ];

  meta = {
    description = "Alternative to kubectx and kubens with context isolation, multi-cluster execution and more";
    homepage = "https://github.com/idebeijer/kubert";
    changelog = "https://github.com/idebeijer/kubert/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ idebeijer ];
    mainProgram = "kubert";
  };
})
