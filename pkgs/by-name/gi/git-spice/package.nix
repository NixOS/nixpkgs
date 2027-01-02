{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  git,
  nix-update-script,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "git-spice";
  version = "0.33.0";

  src = fetchFromGitHub {
    owner = "abhinav";
    repo = "git-spice";
    tag = "v${finalAttrs.version}";
    hash = "sha256-68kVli8C/OQ90rOVkF61Q2D8+l/Ca8AMNfxNnWwcN8A=";
  };

  vendorHash = "sha256-6Tb5uJkkco4B3Ri6ngL1Uc3G55SbzQc4rZlmIUr5Slg=";

  subPackages = [ "." ];

  nativeBuildInputs = [ installShellFiles ];

  nativeCheckInputs = [ git ];

  buildInputs = [ git ];

  ldflags = [
    "-s"
    "-X=main._version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  postInstall = ''
    # Import path ends in "gs", so we get a "gs" binary,
    # but the binary is intended to be called "git-spice".
    mv "$out/bin/gs" "$out/bin/git-spice"
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd git-spice \
      --bash <($out/bin/git-spice shell completion bash) \
      --zsh <($out/bin/git-spice shell completion zsh) \
      --fish <($out/bin/git-spice shell completion fish)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Manage stacked Git branches";
    homepage = "https://abhinav.github.io/git-spice/";
    changelog = "https://github.com/abhinav/git-spice/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.vinnymeller ];
    mainProgram = "git-spice";
  };
})
