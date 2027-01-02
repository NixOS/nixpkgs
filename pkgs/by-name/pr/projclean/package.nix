{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "projclean";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "sigoden";
    repo = "projclean";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jVOuC8TIIKr0Ns6moVl4RbUkNrEZ58RbsjuwaE7HUF0=";
  };

  cargoHash = "sha256-1Yls/RWmQFJc1qarzc2EngzjxdEaONw1Yd8oEzdtivo=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Project dependencies & build artifacts cleanup tool";
    homepage = "https://github.com/sigoden/projclean";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ chillcicada ];
    mainProgram = "projclean";
  };
})
