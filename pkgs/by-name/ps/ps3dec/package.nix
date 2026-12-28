{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ps3dec";
  version = "3.0.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Redrrx";
    repo = "ps3dec";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MiHLGkQRn/J8l2KTP/kRLREqOJhS+vUfZhWczMs6hmQ=";
  };

  cargoHash = "sha256-vvN1qnnkC1Aen5kTU5+UW2p9vkmLg8ST9Gfe+v8rWWo=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Decrypter for PlayStation 3 disc images";
    homepage = "https://github.com/Redrrx/ps3dec";
    changelog = "https://github.com/Redrrx/ps3dec/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "ps3dec";
  };
})
