{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule {
  pname = "pkgsite";
  version = "0.8.0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "golang";
    repo = "pkgsite";
    rev = "f32d4cfe593b19075ab5183c10b9b2833c61e453";
    hash = "sha256-wzKmUMpn/+rnm6lHzRwlbWWAhkhxiRnevYw0KuCX1WE=";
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
