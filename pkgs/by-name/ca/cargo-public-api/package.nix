{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  curl,
  openssl,
  rustup,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-public-api";
  version = "0.53.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-iB5frHE/e+5d49C4CP/M+aL0PIWfqB9bgrjw/uTwfOw=";
  };

  cargoHash = "sha256-2fB7iQsoQCRb7e35GX79KLSSxEubBAT2lpz9ZeCNmOw=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    curl
    openssl
    rustup # required when a crate specifies a custom rust toolchain
  ];

  # Tests fail
  doCheck = false;

  meta = {
    description = "List and diff the public API of Rust library crates between releases and commits. Detect breaking API changes and semver violations";
    mainProgram = "cargo-public-api";
    homepage = "https://github.com/cargo-public-api/cargo-public-api";
    changelog = "https://github.com/cargo-public-api/cargo-public-api/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ matthiasbeyer ];
  };
})
