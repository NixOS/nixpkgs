{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cell";
  version = "0.5.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "garritfra";
    repo = "cell";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/YQLZUBdIejMoCvXCbJDby5DSyU+sxjqVJ8hCH6RUPA=";
  };

  cargoHash = "sha256-pUVrZw1SVQU93a577pUb1hIufgVluSPp12U2AvoR1nc=";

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
