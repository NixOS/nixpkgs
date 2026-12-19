{
  lib,
  rustPlatform,
  fetchFromTangled,
  pkg-config,
  aws-lc,
  zstd,
  rust-jemalloc-sys,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tangled-knot";
  version = "1.20.2";

  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:j5hmlfdrwkvtxm7cjmu7j2is";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k5qfFx6arXOLVx1lVnzSVZtUfaUL87HK6mlVwbRJ2/Y=";
  };

  cargoHash = "sha256-5aLpTKwO720S/9WROkh/mLcqHLpve8eSUsMTm/h5fHM=";

  cargoBuildFlags = [
    "--package=knot-server"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
    rust-jemalloc-sys
  ];

  checkInputs = [
    sqlite
  ];

  doCheck = false; # currently hits rustc recursion limits

  meta = {
    description = "Git server for the federated ATProto forge Tangled";
    homepage = "https://tangled.org/tangled.org/core/tree/master/knot2";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      niklaskorz
    ];
    mainProgram = "knot-server";
  };
})
