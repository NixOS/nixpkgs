{
  lib,
  stdenv,
  buildGo127Module,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  dart-sass,
  git,
  coreutils,
}:

buildGo127Module (finalAttrs: {
  pname = "shopware-cli";
  version = "0.22.1";
  src = fetchFromGitHub {
    repo = "shopware-cli";
    owner = "shopware";
    tag = finalAttrs.version;
    hash = "sha256-RtqXqcK3sEbYsq7ZVehpS2wE6n534WmxuWp1goKN5Bw=";
  };

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];
  nativeCheckInputs = [
    git
    dart-sass
    coreutils
  ];

  vendorHash = "sha256-IX/Mzw97HbGje7i+tiGK3IQAmdauPftDNW88y0T3/b0=";

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd shopware-cli \
      --bash <($out/bin/shopware-cli completion bash) \
      --zsh <($out/bin/shopware-cli completion zsh) \
      --fish <($out/bin/shopware-cli completion fish)
  '';

  preFixup = ''
    wrapProgram $out/bin/shopware-cli \
      --prefix PATH : ${lib.makeBinPath [ dart-sass ]}
  '';

  # Fix checks that expect /bin/<tools>, these paths don't exist during nix-build
  preCheck = ''
    substituteInPlace ./internal/verifier/cancellation_test.go \
      --replace-fail "/bin/sleep" "${coreutils}/bin/sleep"

    substituteInPlace ./internal/verifier/composer_test.go \
      --replace-fail "/bin/mkdir" "${coreutils}/bin/mkdir" \
      --replace-fail "/bin/sleep" "${coreutils}/bin/sleep" \
      --replace-fail "/bin/rm" "${coreutils}/bin/rm"

    substituteInPlace ./internal/verifier/invocation_test.go \
      --replace-fail "/bin/mkdir" "${coreutils}/bin/mkdir" \
      --replace-fail "/bin/cat" "${coreutils}/bin/cat"

    substituteInPlace ./internal/verifier/rector_test.go \
      --replace-fail "/bin/mkdir" "${coreutils}/bin/mkdir"
  '';

  ldflags = [
    "-s"
    "-w"
    "-X 'github.com/shopware/shopware-cli/cmd.version=${finalAttrs.version}'"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Command line tool for Shopware 6";
    mainProgram = "shopware-cli";
    homepage = "https://github.com/shopware/shopware-cli";
    changelog = "https://github.com/shopware/shopware-cli/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      shyim
      maltejanz
    ];
  };
})
