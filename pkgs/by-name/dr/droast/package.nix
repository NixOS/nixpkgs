{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "droast";
  version = "1.9.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "immanuwell";
    repo = "dockerfile-roast";
    tag = finalAttrs.version;
    hash = "sha256-ff6+hn7/sjo2ojK8wa5hHXUlLLmPxYUMSM+N1BntwB4=";
  };

  cargoHash = "sha256-wUJRXpzJ0x/Os8sMS+7+4PiDeIdvxb1xLUNWd77DjVw=";

  # Some CLI tests require the source tree to be a Git checkout, which is not
  # available from the release archive used by fetchFromGitHub.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Opinionated Dockerfile linter";
    homepage = "https://github.com/immanuwell/dockerfile-roast";
    changelog = "https://github.com/immanuwell/dockerfile-roast/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.immanuwell ];
    mainProgram = "droast";
  };
})
