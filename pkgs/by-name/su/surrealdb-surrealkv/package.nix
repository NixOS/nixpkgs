{
  fetchFromGitHub,

  surrealdb,
}:
(surrealdb.override { backend = "surrealkv"; }).overrideAttrs (
  finalAttrs: previousAttrs: {
    version = "4.0.2";
    src = fetchFromGitHub {
      inherit (previousAttrs.src) owner repo;
      tag = "v${finalAttrs.version}";
      hash = "sha256-xHSDT7UCWcv4KdVpDyPGoxlwCY6XecfxgBsRoMnZE+k=";
    };
    cargoHash = "sha256-GuFirWm1n+GUWFv9UgFElnThL4KV1K17udspXGJxjvY=";
  }
)
