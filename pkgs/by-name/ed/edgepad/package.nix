{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "edgepad";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "assembledev";
    repo = "edgepad";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yuwYSA036/H4U3W7uEeVBnep2JzmvJcp+B2d+cHBh4U=";
  };

  cargoHash = "sha256-K365BIWI9I88vAF3+jQNfSVa2iK0+mAx4twimOCmk3E=";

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
