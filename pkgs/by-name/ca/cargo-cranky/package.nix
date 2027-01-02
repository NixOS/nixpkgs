{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-cranky";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "ericseppanen";
    repo = "cargo-cranky";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dQUgox8TypYxQEIpvNuH4Vv85QGxTqEjXUh3JmXXomg=";
  };

  cargoHash = "sha256-dRoLROlkh+9nIWPHhHbCSkUIM/8RbJVyu+07bS3erTA=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Easy to configure wrapper for Rust's clippy";
    mainProgram = "cargo-cranky";
    homepage = "https://github.com/ericseppanen/cargo-cranky";
    changelog = "https://github.com/ericseppanen/cargo-cranky/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = [ lib.maintainers.progrm_jarvis ];
  };
})
