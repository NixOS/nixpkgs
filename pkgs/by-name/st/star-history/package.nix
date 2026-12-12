{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  openssl,
  aws-lc,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "star-history";
  version = "1.0.35";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-vGFbH4Y3bkmFwoO05bkU6UwrfMz1RsyLTf+W+OGLzR4=";
  };

  cargoHash = "sha256-66M1fTL+QjAvmMWH3VZ4kWBeBhLb7yUvjjCW2qOHGWw=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    openssl
  ];

  meta = {
    description = "Command line program to generate a graph showing number of GitHub stars of a user, org or repo over time";
    homepage = "https://github.com/dtolnay/star-history";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = [ lib.maintainers.matthiasbeyer ];
    mainProgram = "star-history";
  };
})
