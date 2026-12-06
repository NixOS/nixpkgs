{
  lib,
  rustPlatform,
  fetchFromGitHub,
  perl,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "prnsd";
  version = "0.3.8";

  src = fetchFromGitHub {
    owner = "KenAKAFrosty";
    repo = "Prns";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eJ/r0OJPc6ZvHv1EJ2q9rk0RKqZECqFXSR+nacRIh0k=";
  };

  cargoHash = "sha256-Jijbp4RtIAU12D0SypdKC86rQ3ypeq4Zs1PSxYrgRAI=";

  cargoRoot = "prnsd";
  buildAndTestSubdir = "prnsd";

  buildNoDefaultFeatures = true;
  buildFeatures = [
    "tokio-host"
    "observability"
    "tray"
  ];
  cargoBuildFlags = [
    "--package"
    "prnsd"
    "--bin"
    "prnsd"
  ];

  env.PRNS_BUILD_COMMIT = "f4d5dcb8ffaaa0b87e96974c4cd8676b11c7a82a";

  nativeBuildInputs = [ perl ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Thin daemon host for the Personal Reticulum engine";
    homepage = "https://reticulum.rs";
    changelog = "https://github.com/KenAKAFrosty/Prns/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ levonk ];
    mainProgram = "prnsd";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
  };
})
