{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-limit";
  version = "0.0.13";

  src = fetchFromGitHub {
    owner = "cargo-limit";
    repo = "cargo-limit";
    tag = finalAttrs.version;
    sha256 = "sha256-mtVH+jvB2S/TLv+hpWXlwux13VTI6aKrXwnSbgRPSas=";
  };

  cargoHash = "sha256-FQJ5DpA7vKtviwtYfmmvY50vMY21QsJk+9pi0iX9eWY=";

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
