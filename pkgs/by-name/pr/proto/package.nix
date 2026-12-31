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
  version = "0.65.3";

  src = fetchFromGitHub {
    owner = "titon";
    repo = "proto";
    rev = "v${finalAttrs.version}";
    hash = "sha256-0LODDN2TUhJe376FcHBK7i18NR66gMAvlPq18tig2ZQ=";
  };

  cargoHash = "sha256-IIEQ/AS1lZTj2UpNHs3wXvfjFD4+LuDeS4xZUBE7+yg=";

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
    homepage = "https://titon.dev/proto";
    changelog = "https://github.com/titon/proto/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nokazn ];
    mainProgram = "proto";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
