{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  cacert,
  installShellFiles,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cfspeedtest";
  version = "2.3.2";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "code-inflation";
    repo = "cfspeedtest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/D1HP2sfgysmnHv+15x4nLg5UZ+fgOn0YHDuOULHyJ8=";
  };

  cargoHash = "sha256-195Blo6MM6HqA/aY5v6I9uOB+Ot6Q1iX4SJuBs5lbK0=";

  buildInputs = [ aws-lc ];

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd cfspeedtest \
      --bash <($out/bin/cfspeedtest --generate-completion bash) \
      --fish <($out/bin/cfspeedtest --generate-completion fish) \
      --powershell <($out/bin/cfspeedtest --generate-completion powershell) \
      --zsh <($out/bin/cfspeedtest --generate-completion zsh)
  '';

  nativeCheckInputs = [ cacert ];

  # require internet access
  checkFlags = map (t: "--skip=${t}") [
    "speedtest::tests::test_fetch_metadata_integration"
    "speedtest::tests::test_fetch_metadata_ipv6_timeout_error"
  ];

  meta = {
    description = "Unofficial CLI for speed.cloudflare.com";
    homepage = "https://github.com/code-inflation/cfspeedtest";
    changelog = "https://github.com/code-inflation/cfspeedtest/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      colemickens
      stepbrobd
    ];
    mainProgram = "cfspeedtest";
  };
})
