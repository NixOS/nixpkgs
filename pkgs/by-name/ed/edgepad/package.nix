{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "edgepad";
  version = "0.5.0";

  src = fetchFromGitHub {
    owner = "assembledev";
    repo = "edgepad";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dboNBS7mrgXzc5Dvhfg3k0oPWzSnbQinQZBfrP1A31o=";
  };

  cargoHash = "sha256-yMYpX9WEB3QgXhSre6W1Oi7IsIQPKtUp/z1D1Emep/s=";

  postInstall = ''
    install -Dm644 packaging/70-edgepad.rules "$out/lib/udev/rules.d/70-edgepad.rules"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Run commands with touchpad edge gestures";
    homepage = "https://github.com/assembledev/edgepad";
    changelog = "https://github.com/assembledev/edgepad/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = [ lib.maintainers.assembledev ];
    platforms = lib.platforms.linux;
    mainProgram = "edgepad";
  };
})
