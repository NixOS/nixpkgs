{
  buildDunePackage,
  fetchpatch,
  tls,
  async,
  cstruct-async,
  core,
  mirage-crypto-rng,
}:

buildDunePackage {
  pname = "tls-async";

  inherit (tls) src version;

  patches = [
    # Compatibility with x509 ≥ 1.2.1
    (fetchpatch {
      url = "https://github.com/mirleft/ocaml-tls/commit/caafc4b973f7e06b41c2d3b743f6e4f3b6426898.patch";
      hash = "sha256-U/1rAfZB5Rf99d4H+3QNufbN1AjEpx8jZwQdesuRY/o=";
    })
  ];

  minimalOCamlVersion = "4.14";

  doCheck = true;

  propagatedBuildInputs = [
    async
    core
    cstruct-async
    mirage-crypto-rng
    tls
  ];

  meta = tls.meta // {
    description = "Transport Layer Security purely in OCaml, Async layer";
  };
}
