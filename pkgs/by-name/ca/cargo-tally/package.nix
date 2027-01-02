{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-tally";
  version = "1.0.87";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-I/I1XTvWJbh9UwgTm32MtR12t3mgXR34DGLNSt8W3UA=";
  };

  cargoHash = "sha256-DdVy5XctNdY+JpggN4QHDrUi5EMgzwDIljueUV3j2sE=";

  meta = {
    description = "Graph the number of crates that depend on your crate over time";
    mainProgram = "cargo-tally";
    homepage = "https://github.com/dtolnay/cargo-tally";
    changelog = "https://github.com/dtolnay/cargo-tally/releases/tag/${finalAttrs.version}";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      matthiasbeyer
    ];
  };
})
