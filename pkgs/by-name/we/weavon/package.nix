{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "weavon";
  version = "0.3.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "weavon";
    repo = "weavon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ewP8bJMkeHtR9SvGiU9QKZhrlG3qXNgPLr67Bbrclbg=";
  };

  cargoHash = "sha256-bN9hqzqZ2B6GrTUAe1hleY52cZIOqv6JtAU8wveXlNE=";

  cargoBuildFlags = [
    "--package"
    "weavon-cli"
  ];

  cargoTestFlags = finalAttrs.cargoBuildFlags ++ [
    "--lib"
    "--bins"
  ];

  checkFlags = [
    # fail because "/ is owned by nobody"
    "--skip=native::trust::tests::the_guard_checks_the_bytes_that_the_caller_runs_and_not_the_file"
    "--skip=native::trust::tests::the_rule_check_of_a_program_comes_before_its_hash"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd weavon \
      --bash <($out/bin/weavon completions bash) \
      --fish <($out/bin/weavon completions fish) \
      --zsh <($out/bin/weavon completions zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Pandoc-compatible document converter written in Rust";
    longDescription = ''
      Weavon is a fast, single-binary document converter and publishing tool written in Rust.
      It turns Markdown, Word, HTML, LaTeX, PDF, and dozens of other formats into each other,
      and it works as a drop-in replacement for Pandoc.
    '';
    homepage = "https://weavon.org";
    changelog = "https://github.com/weavon/weavon/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ haansn08 ];
    mainProgram = "weavon";
  };
})
