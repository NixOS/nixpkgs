{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "avdl";
  version = "0.1.11+1.12.2";

  src = fetchFromGitHub {
    owner = "jonhoo";
    repo = "avdl";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Jq9GVQraEJkYa4sG7g84oSd7Uo9+lq3oLml0s3pzB1s=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-06lI/0asLD2cHSLJ7Ch87nTjGAOPAKKel2AO6M0nD5w=";

  meta = {
    description = "Rust port of avro-tools' IDL tooling";
    homepage = "https://github.com/jonhoo/avdl";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ck3d ];
    mainProgram = "avdl";
  };
})
