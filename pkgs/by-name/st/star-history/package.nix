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
  version = "1.0.36";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-KylRCzoSFk8q7mh/mnVOpcDD5bWzjlYuiAit2MqhjRY=";
  };

  cargoHash = "sha256-gd6seju1qub7VEZpsisfAUgwDBe1HLOWKVTmol1aVWA=";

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
