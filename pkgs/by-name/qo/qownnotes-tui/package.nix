{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  sqlite,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "qownnotes-tui";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.4";
=======
<<<<<<< HEAD
  version = "1.3.4";
=======
  version = "1.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.0";
=======
  version = "1.3.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "qownnotes";
    repo = "qownnotes-tui";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-87qIvN/LqAfwRAt12FFKgm7PjlGnO7tYX0YdN2yMPrs=";
  };

  cargoHash = "sha256-MxZTHeE/1uAnf1Luzzyy1YQk85dVWjjdHPgdieMjv2s=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-K+f/Inezqo9I5OHp84FyhbLTAjEnxZ00M6spX/pk3Rk=";
  };

  cargoHash = "sha256-mtRzOt4az2HY+jPcK7j+nqGuDefDVkzB8GdKZdgIups=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-87qIvN/LqAfwRAt12FFKgm7PjlGnO7tYX0YdN2yMPrs=";
  };

  cargoHash = "sha256-MxZTHeE/1uAnf1Luzzyy1YQk85dVWjjdHPgdieMjv2s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ sqlite ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd qownnotes-tui \
      --bash <($out/bin/qownnotes-tui --generate-completion bash) \
      --fish <($out/bin/qownnotes-tui --generate-completion fish) \
      --zsh <($out/bin/qownnotes-tui --generate-completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Keyboard-first terminal browser for QOwnNotes-compatible note folders";
    homepage = "https://github.com/qownnotes/qownnotes-tui";
    changelog = "https://github.com/qownnotes/qownnotes-tui/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ pbek ];
    mainProgram = "qownnotes-tui";
    platforms = lib.platforms.unix;
  };
})
