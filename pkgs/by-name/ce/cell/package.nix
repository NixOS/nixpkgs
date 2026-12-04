{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cell";
  version = "0.5.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "garritfra";
    repo = "cell";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MQOKuOQpo3uH3ERWsaOSzIszDKe2UFHOysXRGMK+X88=";
  };

  cargoHash = "sha256-F1XuremAuk6qYdLX9zUfqMj6g0WO4fUWLcQkaZPoZW0=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast terminal spreadsheet editor with Vim keybindings";
    homepage = "https://github.com/garritfra/cell";
    changelog = "https://github.com/garritfra/cell/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ airrnot ];
    mainProgram = "cell";
  };
})
