{
  fetchFromGitHub,
  fetchpatch,
  icu,
  lib,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "dolt";
  version = "1.86.6";

  src = fetchFromGitHub {
    owner = "dolthub";
    repo = "dolt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OVoREOeVTuRMot6nfpxAfnxRFcTLpZWsIRcg/yk/rMg=";
  };

  patches = [
    (fetchpatch {
      name = "CVE-2026-150802.patch";
      url = "https://github.com/dolthub/dolt/commit/02e7ca4b840f47e74ab27af7c75fa75c75e70c04.patch";
      hash = "sha256-3Q9hEdESCXodVHVdd9DNa2Cd6s7//XCgeMjK/cpN3cQ=";
    })
  ];

  modRoot = "./go";
  subPackages = [ "cmd/dolt" ];
  vendorHash = "sha256-8Ls+ANNiE1yBgZuAnDp+FcU4rCiWwSKGo2jTjXVbWFo=";
  proxyVendor = true;
  doCheck = false;

  buildInputs = [ icu ];

  meta = {
    description = "Relational database with version control and CLI a-la Git";
    mainProgram = "dolt";
    homepage = "https://github.com/dolthub/dolt";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
