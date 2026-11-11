{
  lib,
  fetchFromGitHub,
  rustPlatform,

  aws-lc,
  cacert,
  makeWrapper,
  openssl,
  pkg-config,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;
  pname = "p2poolv2";
  version = "0.19.1";
  useNextest = true;

  src = fetchFromGitHub {
    owner = "p2poolv2";
    repo = "p2poolv2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rqiKbAIYHFc7kB4B+AKoIdnjCpBbqgYdOJTpBUeWjVI=";
  };

  cargoHash = "sha256-1nFJRIimM5N6aKIRJ3zxOWlb/1zDhOgnGb6sxUaCwkY=";

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    pkg-config
    openssl
    cacert
    makeWrapper
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  postInstall = ''
    # copy static api files
    mkdir -p $out/share/p2poolv2
    cp -r p2poolv2_api/static $out/share/p2poolv2/static
    # --set-default: a user-supplied P2POOL_STATIC_DIR still wins
    wrapProgram $out/bin/p2poolv2 --set-default P2POOL_STATIC_DIR $out/share/p2poolv2/static
  '';

  meta = {
    description = "Peer-to-peer Bitcoin mining pool where miners coordinate directly and verify their rewards without centralized operators";
    license = with lib.licenses; [
      asl20
      mit
    ];

    maintainers = with lib.maintainers; [
      adevries17
      msgilligan
    ];
    mainProgram = "p2poolv2";
  };
})
