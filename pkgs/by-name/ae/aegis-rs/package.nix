{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "aegis-rs";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "Granddave";
    repo = "aegis-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b7+srs/yhrVKapN9dyXEd0DmhLkvEFTIS/1HeA+C/K8=";
  };
  cargoHash = "sha256-2b0MxY15oAaG+7rcxhYD3RpGsDBqMqmpMqRCFyRyONc=";

  passthru.updateScript = nix-update-script { };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Aegis compatible OTP generator for the CLI";
    homepage = "https://github.com/Granddave/aegis-rs";
    changelog = "https://github.com/Granddave/aegis-rs/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ granddave ];
    mainProgram = "aegis-rs";
  };
})
