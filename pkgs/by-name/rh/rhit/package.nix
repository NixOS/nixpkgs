{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rhit";
  version = "2.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Canop";
    repo = "rhit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MzhXCLOSOmwRkvL+ORYw1H/kJrMwEtzrp4fxB33xARI=";
  };

  cargoHash = "sha256-1Ac7S7JYMVta7sc9WVH7f7iHPI8FVm8UzhV98CgeEGk=";

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://dystroy.org/rhit/";
    description = "Nginx log explorer";
    changelog = "https://github.com/Canop/rhit/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [ mit ];
    maintainers = with lib.maintainers; [ Cameo007 ];
    mainProgram = "rhit";
  };
})
