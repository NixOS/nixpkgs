{
  alcobar,
  buildDunePackage,
  bytesrw,
  cmdliner,
  dune-build-info,
  fetchFromGitHub,
  fmt,
  git,
  jsont,
  lib,
  logs,
  markup,
  mdx,
  mtime,
  psq,
  python3,
  uri,
}:

buildDunePackage (finalAttrs: {
  pname = "cascade";
  version = "1.3.0";
  minimalOCamlVersion = "5.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "samoht";
    repo = "cascade";
    tag = finalAttrs.version;
    hash = "sha256-ue9g+XI36AY7VlBLpcheYG1WbS7hPBtdqSaN22G52R8=";
  };

  propagatedBuildInputs = [
    dune-build-info
    fmt
    logs
    markup
    mtime
    psq
    uri
  ];
  buildInputs = [
    cmdliner
  ];

  nativeCheckInputs = [
    git
    mdx.out
    python3
  ];
  checkInputs = [
    (mdx.override { inherit logs; })
    alcobar
    bytesrw
    jsont
  ];
  doCheck = true;

  meta = {
    description = "CSS generation and manipulation library for OCaml";
    homepage = "https://github.com/samoht/cascade";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vog ];
  };
})
