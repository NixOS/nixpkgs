{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "autotouch";
  version = "0.2.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Autotouch-AI";
    repo = "autotouch-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NkrMlhoppZYFrxdiuaA4FLrglxGhOZkUQ0mSWbPpnpE=";
  };

  vendorHash = null;

  subPackages = [ "cmd/autotouch" ];

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line interface for the Autotouch AI REST API";
    homepage = "https://www.autotouch.ai";
    changelog = "https://github.com/Autotouch-AI/autotouch-go/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nicolonic ];
    mainProgram = "autotouch";
  };
})
