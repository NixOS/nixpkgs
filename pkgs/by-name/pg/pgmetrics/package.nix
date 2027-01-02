{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "pgmetrics";
  version = "1.20.0";

  src = fetchFromGitHub {
    owner = "rapidloop";
    repo = "pgmetrics";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-dL3nGixMr72CSVdxjxwNJux7x4R9jMsF2eDJF0TicrA=";
  };

  vendorHash = "sha256-kMpnxaVUtkjQLfRjZo1UIfn8ZBlaQpgYR+OxKbNyMcM=";

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  meta = {
    homepage = "https://pgmetrics.io/";
    description = "Collect and display information and stats from a running PostgreSQL server";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "pgmetrics";
  };
})
