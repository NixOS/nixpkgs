{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  installShellFiles,
  makeWrapper,
  nix-update-script,
  stdenv,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "oasdiff";
  version = "1.43.0";

  __darwinAllowLocalNetworking = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "oasdiff";
    repo = "oasdiff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wyqwE/U7yhTd+E3wc7LAcOFVKB7nbRoETmcUasMEvOg=";
  };

  vendorHash = "sha256-p+cX/UKgM7GkymBoWdyRcS4l9CPUygduRe7SQp2PuiA=";

  subPackages = [ "." ];

  env = {
    CGO_ENABLED = 0;
    GOFLAGS = "-trimpath";
  };

  ldflags = [
    "-s"
    "-X github.com/oasdiff/oasdiff/build.Version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];
  nativeCheckInputs = [ gitMinimal ];

  postInstall = ''
    wrapProgram $out/bin/oasdiff \
      --prefix PATH : ${lib.makeBinPath [ gitMinimal ]}
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd oasdiff \
      --bash <($out/bin/oasdiff completion bash) \
      --fish <($out/bin/oasdiff completion fish) \
      --zsh <($out/bin/oasdiff completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Find breaking changes in OpenAPI specifications";
    homepage = "https://github.com/oasdiff/oasdiff";
    changelog = "https://github.com/oasdiff/oasdiff/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fabianhjr ];
    mainProgram = "oasdiff";
  };
})
