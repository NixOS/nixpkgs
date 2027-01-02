{
  lib,
  buildGoModule,
  fetchFromGitHub,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "dnspyre";
  version = "3.12.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Tantalor93";
    repo = "dnspyre";
    rev = "v${finalAttrs.version}";
    hash = "sha256-gHKT/MKdWedwDm7aVVZdS/F2ukhup1JTDu94Pq1VDoA=";
  };

  vendorHash = "sha256-dcr7I8G8BJd/4nlvy+Ig1So2S4PmVX/KthcPiPFP1Gg=";

  ldflags = [
    "-s"
    "-w"
    "-X"
    "github.com/tantalor93/dnspyre/v3/cmd.Version=${finalAttrs.version}-${stdenv.hostPlatform.go.GOOS}-${stdenv.hostPlatform.go.GOARCH}"
  ];

  meta = {
    description = "CLI tool for a high QPS DNS benchmark";
    changelog = "https://github.com/Tantalor93/dnspyre/releases/tag/v${finalAttrs.version}";
    homepage = "https://tantalor93.github.io/dnspyre/";
    license = lib.licenses.mit;
    mainProgram = "dnspyre";
    maintainers = with lib.maintainers; [ redearth ];
  };
})
