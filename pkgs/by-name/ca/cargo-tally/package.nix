{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-tally";
  version = "1.0.83";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-JRj+14al0hFBT9Rs3QWHeLD13ZewN+hW5L7LMHHPCLA=";
  };

  cargoHash = "sha256-oJ5PKLaq6vE9epszj6fECMrld3JdrFQhBomW6mDE3GE=";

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
