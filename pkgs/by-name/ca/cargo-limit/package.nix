{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-limit";
  version = "0.0.14";

  src = fetchFromGitHub {
    owner = "cargo-limit";
    repo = "cargo-limit";
    tag = finalAttrs.version;
    sha256 = "sha256-H9HGh6nP/MGeSnheGF5PnmIWetS+g4FRgDtTa3I6qfo=";
  };

  cargoHash = "sha256-AWcmzq949PYNg3f3BdNPVz+OKMo6G23jZlHtorJwaac=";

  cargoTestFlags = [
    "--lib"
    "--bins"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Cargo subcommand \"limit\": reduces the noise of compiler messages";
    homepage = "https://github.com/cargo-limit/cargo-limit";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      otavio
      matthiasbeyer
    ];
  };
})
