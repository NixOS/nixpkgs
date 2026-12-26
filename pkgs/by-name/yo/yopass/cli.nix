{
  aws-lc,
  pkg-config,
  rustPlatform,
  src,
  version,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yopass-cli";
  inherit version src;

  __structuredAttrs = true;

  cargoRoot = "cli";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-FijGb6mF1a0mitkQHpAO8iZ6jictCrX1TzQE/CLkPN0=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  cargoTestFlags = [
    "--bin"
    "yopass"
  ];
})
