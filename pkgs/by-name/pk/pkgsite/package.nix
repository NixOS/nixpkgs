{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule {
  pname = "pkgsite";
  version = "0.7.0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "golang";
    repo = "pkgsite";
    rev = "17388929f9be566ff7de27f4781bf9b95472f4a5";
    hash = "sha256-5cRCDXVNG7meQ645GvFpGw1cKNNpeea7d6SFpdakTuI=";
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
