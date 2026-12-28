{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "reticulum-go";
  version = "1.6.4";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Quad4-Software";
    repo = "Reticulum-Go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ulHEI5SDnS7c/25DrUsGeMWCVBMkPtW+Qcf95hdJW0c=";
  };

  vendorHash = null;

  subPackages = [ "cmd/reticulum-go" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.defaultVersion=${finalAttrs.version}"
  ];

  # Required for some tests on darwin.
  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/Quad4-Software/Reticulum-Go/releases/tag/${finalAttrs.src.tag}";
    description = "High-performance Go implementation of the Reticulum Network Stack";
    homepage = "https://github.com/Quad4-Software/Reticulum-Go";
    license = lib.licenses.reticulum;
    mainProgram = "reticulum-go";
    maintainers = [ ];
  };
})
