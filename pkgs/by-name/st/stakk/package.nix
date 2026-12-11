{
  stdenv,
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stakk";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.0.10";
=======
<<<<<<< HEAD
  version = "3.0.10";
=======
  version = "3.0.12";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.0.12";
=======
  version = "3.0.10";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "glennib";
    repo = "stakk";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-gsD0Ggl/C9WTt/dyBBlqSt6LqsaAAEmKBGwICcBn7p8=";
  };

  cargoHash = "sha256-BEQb54EZDa7hj4opoFLauxGTwUIbxazhCYqtdBjfj8s=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-Msd26CH0HH1UD1OYGmEGRd3eYcAaLIybaUz9VYZQ8Mw=";
  };

  cargoHash = "sha256-5WUrzkE2EaFGHgSwxU0v0F2uCiV3zY4HY21LPedUKEQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-gsD0Ggl/C9WTt/dyBBlqSt6LqsaAAEmKBGwICcBn7p8=";
  };

  cargoHash = "sha256-BEQb54EZDa7hj4opoFLauxGTwUIbxazhCYqtdBjfj8s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  useNextest = true;
  # The forgejo transport tests build a reqwest client, which needs a CA bundle.
  nativeCheckInputs = [ cacert ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    installShellFiles
    versionCheckHook
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd stakk \
      --bash <($out/bin/stakk completions bash) \
      --fish <($out/bin/stakk completions fish) \
      --zsh <($out/bin/stakk completions zsh) \
  '';

  passthru.updateScript = nix-update-script { };
  __structuredAttrs = true;

  meta = {
    description = "Bridge Jujutsu (jj) bookmarks to GitHub stacked pull requests";
    homepage = "https://github.com/glennib/stakk";
    changelog = "https://github.com/glennib/stakk/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [
      voidlily
      Br1ght0ne
    ];
    mainProgram = "stakk";
  };
})
