{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule {
  pname = "pkgsite";
  version = "0.7.0-unstable-2026-11-24";

  src = fetchFromGitHub {
    owner = "golang";
    repo = "pkgsite";
    rev = "5cdc9874e632134a9e6731363058ee74398fc0ba";
    hash = "sha256-Y8XSu8HFI2C2WBIO/ooAXF/J/cCl4I3v4M85PegTnjs=";
  };

  vendorHash = "sha256-5zVjM8FENCWNa+zxjIPzY6uV8+j5L3jsqoFtfouRVkA=";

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
