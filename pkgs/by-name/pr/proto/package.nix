{
  lib,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  makeBinaryWrapper,
  openssl,
  pkg-config,
  perl,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "proto";
  version = "0.65.2";

  src = fetchFromGitHub {
    owner = "moonrepo";
    repo = "proto";
    rev = "v${finalAttrs.version}";
    hash = "sha256-DhtYzdq5bN6Z+RKGAjgWc8FksdYHnIQ3qfOhbnc0Mjo=";
  };

  cargoHash = "sha256-xvR7c/m5S7j7D8WTOPxH2gbAJnYL0BOhzgS4G+RR62E=";

  buildInputs = [
    aws-lc
    zstd
    openssl
  ];

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
    perl
  ];

  # Tests requires network access
  doCheck = false;
  cargoBuildFlags = [
    "--bin=proto"
    "--bin=proto-shim"
  ];

  postInstall = ''
    # proto looks up a proto-shim executable file in $PROTO_LOOKUP_DIR
    wrapProgram $out/bin/proto \
      --set PROTO_LOOKUP_DIR $out/bin
  '';

  __structuredAttrs = true;

  meta = {
    description = "Pluggable multi-language version manager";
    longDescription = ''
      proto is a pluggable next-generation version manager for multiple programming languages. A unified toolchain.
    '';
    homepage = "https://moonrepo.dev/proto";
    changelog = "https://github.com/moonrepo/proto/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nokazn ];
    mainProgram = "proto";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
