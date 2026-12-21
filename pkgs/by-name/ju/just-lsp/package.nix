{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "just-lsp";
  version = "0.13.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "terror";
    repo = "just-lsp";
    tag = finalAttrs.version;
    hash = "sha256-1z59ATkXxASLir2NgMSqu8QD0oWKekBl7G5rDuXL31Q=";
  };

  cargoHash = "sha256-benQp2YxU4S3wPH5QAkb+D82Zwi1Z7Twef63/StFg/w=";

  # The release profile disables the debug_assert! that
  # tree_walker::tests::find_unknown_kind expects to panic.
  # Use Cargo's default test profile, as upstream CI does.
  checkType = "debug";

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Language server for just";
    homepage = "https://github.com/terror/just-lsp";
    changelog = "https://github.com/terror/just-lsp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.cc0;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "just-lsp";
  };
})
