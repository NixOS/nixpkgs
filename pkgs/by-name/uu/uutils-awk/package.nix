{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-awk";
  version = "0-unstable-2026-12-28";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "awk";
    rev = "924fe4c2037bb6283c2ae8be2bc567d5989623d0";
    hash = "sha256-Usfy51UlPfWtpvx8os5vFEoQb7IJJ4U7uLGhPnd58M0=";
  };

  cargoHash = "sha256-VxQlU4HLnB+B3TJsAWZ/5IIM62c842231uIKvioc8Tc=";

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch"
      "--version-regex=^(?!latest-commit.*)(.*)$"
    ];
  };

  meta = {
    description = "Rust implementation of awk";
    homepage = "https://github.com/uutils/awk";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "awk";
    maintainers = with lib.maintainers; [ kacper-uminski ];
  };
})
