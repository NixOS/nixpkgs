{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule {
  pname = "pkgsite";
  version = "0.8.0-unstable-2026-12-18";

  src = fetchFromGitHub {
    owner = "golang";
    repo = "pkgsite";
    rev = "44572397acc7d2e886c5ee92a653d97a7a825f01";
    hash = "sha256-J+HZRfvSqiEjhCgOOFSZ0t12fn6rVhMk9QmuTST/xS4=";
  };

  vendorHash = "sha256-xnqqqNrAYgbjS2M2z1EITNOdaBdP2kMfBsqhR+dhk/8=";

  subPackages = [ "cmd/pkgsite" ];

  ldflags = [ "-s" ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Official tool to extract and generate documentation for Go projects like pkg.go.dev";
    homepage = "https://github.com/golang/pkgsite";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ phanirithvij ];
    mainProgram = "pkgsite";
  };
}
