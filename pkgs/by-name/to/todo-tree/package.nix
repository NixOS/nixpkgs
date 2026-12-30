{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  git,
  installShellFiles,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "todo-tree";
  version = "5.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "atrtde";
    repo = "todo-tree";
    tag = "v${finalAttrs.version}";
    hash = "sha256-aLWgwLYpFaWbXN479XDMutscXWlf6nNJOzXMl/7RSpo=";
  };

  cargoHash = "sha256-mb2OgSQrGGD5phybbKkBJabHSsdfldk2hekAJiDRuq8=";

  nativeBuildInputs = [
    installShellFiles
  ];

  nativeCheckInputs = [
    git
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installManPage --name todo-tree.1 <($out/bin/todo-tree man)

    installShellCompletion --cmd todo-tree \
      --bash <($out/bin/todo-tree completions bash) \
      --fish <($out/bin/todo-tree completions fish) \
      --zsh <($out/bin/todo-tree completions zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line tool to find and display TODO-style comments in your codebase";
    homepage = "https://github.com/atrtde/todo-tree";
    changelog = "https://github.com/atrtde/todo-tree/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "todo-tree";
  };
})
