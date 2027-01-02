{
  lib,
  rustPlatform,
  fetchFromGitHub,

  aws-lc,
  pkg-config,
  openssl,
  rust-jemalloc-sys,
  zstd,
  testers,
  protobuf,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "surrealdb";
  version = "4.0.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "surrealdb";
    repo = "surrealdb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xHSDT7UCWcv4KdVpDyPGoxlwCY6XecfxgBsRoMnZE+k=";
  };

  cargoHash = "sha256-GuFirWm1n+GUWFv9UgFElnThL4KV1K17udspXGJxjvY=";

  # Upstream hard-codes `aarch64-linux-gnu-gcc` in `.cargo/config.toml`.
  # Remove it so Cargo uses nixpkgs' wrapped C toolchain instead.
  postPatch = ''
    rm .cargo/config.toml
    sed -i '1i #![recursion_limit = "256"]' surrealdb/server/src/lib.rs
  '';

  buildNoDefaultFeatures = true;
  buildFeatures = [
    "allocator"
    "allocation-tracking"
    "http"
    "scripting"
    "storage-mem"
    "storage-surrealkv"
  ];

  env = {
    PROTOC = "${protobuf}/bin/protoc";
    PROTOC_INCLUDE = "${protobuf}/include";
  };

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    openssl
    rust-jemalloc-sys
    zstd
  ];

  doCheck = false;

  checkFlags = [
    # requires docker
    "--skip=database_upgrade"
  ];

  __darwinAllowLocalNetworking = true;

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    command = "surreal version";
  };

  meta = {
    description = "Scalable, distributed, collaborative, document-graph database, for the realtime web";
    homepage = "https://surrealdb.com/";
    mainProgram = "surreal";
    license = lib.licenses.bsl11;
    maintainers = with lib.maintainers; [
      aln730
      sikmir
      happysalada
      siriobalmelli
    ];
  };
})
