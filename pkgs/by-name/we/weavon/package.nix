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
  version = "0.3.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "weavon";
    repo = "weavon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PUo+p8K6BqSV4W7Rdl/eRL4/1XBYOJwf0wO73bFUQBg=";
  };

  cargoHash = "sha256-w8GJRqHFuGQPOpV+pZjjUdafR+NJvXwsTqkDBpMK/2o=";

  cargoBuildFlags = [
    "--package"
    "weavon-cli"
  ];

  cargoTestFlags = finalAttrs.cargoBuildFlags ++ [
    "--lib"
    "--bins"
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
