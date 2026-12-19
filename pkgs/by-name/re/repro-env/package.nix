{
  lib,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  pkg-config,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "repro-env";
  version = "0.4.7";

  src = fetchFromGitHub {
    owner = "kpcyrd";
    repo = "repro-env";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XJir6mUi1Dk+TIutcgl3Mh45160V/k9iJ5mJhQmEIQE=";
  };

  cargoHash = "sha256-ZVe9y+N43vP3Z1zYFObIIrMx9PEGmhFENWDLx7e+u/U=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    changelog = "https://github.com/kpcyrd/repro-env/releases/tag/v${finalAttrs.version}";
    description = "Dependency lockfiles for reproducible build environments";
    homepage = "https://github.com/kpcyrd/repro-env";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = [ ];
    mainProgram = "repro-env";
  };
})
