{
  lib,
  fetchFromGitHub,
  rustPlatform,
  stdenv,
  buildPackages,
  installShellFiles,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vault-tasks-tui";
  version = "2.0.4";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "louis-thevenet";
    repo = "vault-tasks";
    rev = "v${finalAttrs.version}";
    hash = "sha256-pDDhrF3HXr+jaC8+ZutXYtY4wDbZv2i400Y54mKhXCs=";
  };

  cargoHash = "sha256-DpSFP5tt3dWpGK0Cdz3Xy9QcQU258RieDXb0DNGrqTI=";

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = ''
    install -Dm444 desktop/vault-tasks-tui.desktop -t $out/share/applications
  ''
  + (
    let
      vault-tasks-tui =
        if stdenv.buildPlatform.canExecute stdenv.hostPlatform then
          placeholder "out"
        else
          buildPackages.vault-tasks-tui;
    in
    ''
      # vault-tasks-tui tries to load a config file from ~/.config/ before generating completions
      export HOME="$(mktemp -d)"

      installShellCompletion --cmd vault-tasks-tui \
        --bash <(${vault-tasks-tui}/bin/vault-tasks-tui generate-completions bash) \
        --fish <(${vault-tasks-tui}/bin/vault-tasks-tui generate-completions fish) \
        --zsh <(${vault-tasks-tui}/bin/vault-tasks-tui generate-completions zsh)
    ''
  );

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "TUI Markdown Task Manager";
    longDescription = ''
      vault-tasks-tui is a TUI Markdown task manager.
      It will parse any Markdown file or vault and display the tasks it contains.
    '';
    homepage = "https://github.com/louis-thevenet/vault-tasks";
    license = lib.licenses.mit;
    mainProgram = "vault-tasks-tui";
    maintainers = with lib.maintainers; [ louis-thevenet ];
  };
})
