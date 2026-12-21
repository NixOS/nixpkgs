{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "putzen";
  version = "3.3.4";

  src = fetchFromGitHub {
    owner = "sassman";
    repo = "putzen-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZtFwBWPn7PrUw0iWhBGUQYB8CwX59mO68zeTftN18pQ=";
  };

  cargoHash = "sha256-FFqinh6wIyMI+UukU3BpdX5EL96HSHm0MwQvtlvIOuw=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cleaning helper keeping your disk clean of build and dependency artifacts safely";
    homepage = "https://github.com/sassman/putzen-rs";
    changelog = "https://github.com/sassman/putzen-rs/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ adda ];
    mainProgram = "putzen";
  };
})
