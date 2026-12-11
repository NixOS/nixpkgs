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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.3.0";
=======
<<<<<<< HEAD
  version = "2.3.0";
=======
  version = "2.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.3.2";
=======
  version = "2.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "code-inflation";
    repo = "cfspeedtest";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-ut3o5vSd4kiEQ2ymFEHj3SNmHKJTpbm0Dzh9XFCeOP8=";
  };

  cargoHash = "sha256-Rxp0JS6Y8XqSp0dQBzK8KOgIwQm0+TbofInnU2uzpVk=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-/D1HP2sfgysmnHv+15x4nLg5UZ+fgOn0YHDuOULHyJ8=";
  };

  cargoHash = "sha256-195Blo6MM6HqA/aY5v6I9uOB+Ot6Q1iX4SJuBs5lbK0=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-ut3o5vSd4kiEQ2ymFEHj3SNmHKJTpbm0Dzh9XFCeOP8=";
  };

  cargoHash = "sha256-Rxp0JS6Y8XqSp0dQBzK8KOgIwQm0+TbofInnU2uzpVk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
