{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  sqlite,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "biomcp";
  version = "1.0.3";

  src = fetchFromGitHub {
    owner = "genomoncology";
    repo = "biomcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8OiEK+Czo4Q8/u+v23TKqUVZ9ctIRa901nGmyFvsYgQ=";
  };

  # build.rs refuses to build without a full commit hash
  # We need to set the environment variable to a hash
  # https://github.com/genomoncology/biomcp/blob/499b7cb9dc2beec56fa7d38ec52066ab4f142cf3/crates/biomcp/build.rs
  env.BIOMCP_BUILD_REVISION = "499b7cb9dc2beec56fa7d38ec52066ab4f142cf3";

  cargoHash = "sha256-YZ3yNK8Iwdq4cthxh+BAMWv5x8aTRgFTp6aMXbo/b0w=";

  # Otherwise it also builds biodata-convert-example binary
  cargoBuildFlags = [
    "--package"
    "biomcp"
  ];

  doCheck = false;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    sqlite
    zstd
  ];

  meta = {
    description = "Biomedical MCP server and command line tool for PubMed, ClinicalTrials.gov, ClinVar, openFDA and more";
    homepage = "https://biomcp.org";
    license = lib.licenses.mit;
    mainProgram = "biomcp";
    maintainers = [ "artur-sannikov" ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
