{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
  testers,
  osv-scanner,
}:

buildGo127Module (finalAttrs: {
  pname = "osv-scanner";
  version = "2.8.1";

  src = fetchFromGitHub {
    owner = "google";
    repo = "osv-scanner";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Rm3ufuQx7u9kbXDuw0CYLGmpauGqyLtDhwvLnPAfTFE=";
  };

  vendorHash = "sha256-p0FY0uVFjLs77na3xBDxGM4J7lND/FLw6dc3DLfFLzA=";

  subPackages = [
    "cmd/osv-scanner"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/google/osv-scanner/internal/version.OSVVersion=${finalAttrs.version}"
    "-X=main.commit=n/a"
    "-X=main.date=1970-01-01T00:00:00Z"
  ];

  # Tests require network connectivity to query https://api.osv.dev.
  doCheck = false;

  passthru = {
    tests.version = testers.testVersion {
      package = osv-scanner;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Vulnerability scanner written in Go which uses the data provided by https://osv.dev";
    mainProgram = "osv-scanner";
    homepage = "https://github.com/google/osv-scanner";
    changelog = "https://github.com/google/osv-scanner/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      stehessel
    ];
  };
})
