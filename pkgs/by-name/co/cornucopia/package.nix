{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cornucopia";
  version = "1.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cornucopia-rs";
    repo = "cornucopia";
    tag = "cornucopia-v${finalAttrs.version}";
    hash = "sha256-e4J8pF4L11DnAnCSfG3tMR0+NmHzIcR4Cvzb0or5j7I=";
  };

  cargoHash = "sha256-rh66lvqWlJlCqJhEoQLvclORpLAEdkQrDZZn9qLENZI=";

  cargoBuildFlags = [ "--package=cornucopia" ];

  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "cornucopia-v(.*)"
    ];
  };

  meta = {
    description = "Generate type-checked Rust from your PostgreSQL";
    homepage = "https://github.com/cornucopia-rs/cornucopia";
    changelog = "https://github.com/cornucopia-rs/cornucopia/blob/cornucopia-v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ defelo ];
    mainProgram = "cornucopia";
  };
})
