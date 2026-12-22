{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-chef";
  version = "0.1.79";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-4fOHg4fibSosMHkTu441d6Evw/Gt/tOXpw/clib+quM=";
  };

  cargoHash = "sha256-TV/0jX+hk83NVi6WM5UHnLjymClFYt06MUh7yny/Rd8=";

  meta = {
    description = "Cargo-subcommand to speed up Rust Docker builds using Docker layer caching";
    mainProgram = "cargo-chef";
    homepage = "https://github.com/LukeMathWalker/cargo-chef";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kkharji ];
  };
})
