{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "statime";
  version = "0.5.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "pendulum-project";
    repo = "statime";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2gQ3XeNLw/+l0dVh80ms7SqEkzdVrC8AVq9dL1bKESE=";
  };

  cargoHash = "sha256-w0MAYkyBnVAAzCKdAWFINWdOIrBN+lUY3V43C4v4VDI=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Implementation of the Precision Time Protocol (PTP) in Rust";
    homepage = "https://github.com/pendulum-project/statime";
    changelog = "https://github.com/pendulum-project/statime/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [ s0me1newithhand7s ];
    mainProgram = "statime";
    platforms = lib.platforms.linux;
  };
})
