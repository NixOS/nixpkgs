{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "gomtree";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "vbatts";
    repo = "go-mtree";
    rev = "v${finalAttrs.version}";
    hash = "sha256-oYyxpPSeafhhiDgFaEx933cnh4NccZCiVJ8+NnA+EhE=";
  };

  vendorHash = null;

  # test fails with nix due to ro file system
  checkFlags = [ "-skip=^TestXattr$" ];

  subPackages = [ "cmd/gomtree" ];

  ldflags = [
    "-s"
    "-X main.Version=${finalAttrs.version}"
  ];

  meta = {
    description = "File systems verification utility and library, in likeness of mtree(8)";
    changelog = "https://github.com/vbatts/go-mtree/releases/tag/v${finalAttrs.version}";
    homepage = "https://github.com/vbatts/go-mtree";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ phanirithvij ];
    mainProgram = "gomtree";
  };
})
