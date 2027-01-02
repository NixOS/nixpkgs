{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "elastop";
  version = "1.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "acidvegas";
    repo = "elastop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0jwSVy524Nm/WH6grLtTUm24t1g524VcxHriaJgSWEg=";
  };

  vendorHash = "sha256-pRQR8/ujP6ljbbenkOkSAS3OpOxAn7wJvEmv7QfQbpc=";

  ldflags = [ "-s" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "HTOP for Elasticsearch";
    longDescription = "HTOP for Elasticsearch: a live terminal dashboard for cluster health, nodes, indices, indexing and search rates, memory, GC, disk and network";
    homepage = "https://github.com/acidvegas/elastop";
    changelog = "https://github.com/acidvegas/elastop/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "elastop";
  };
})
