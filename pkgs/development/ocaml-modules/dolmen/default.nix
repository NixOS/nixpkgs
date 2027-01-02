{
  lib,
  fetchFromGitHub,
  buildDunePackage,
  menhir,
  menhirLib,
  fmt,
  hmap,
  qcheck,
  uutf,
  dune-site,
}:

buildDunePackage (finalAttrs: {
  pname = "dolmen";
  version = "0.11";

  src = fetchFromGitHub {
    owner = "Gbury";
    repo = "dolmen";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vdnE/kqRF/c/ZdPLeE9mBuNYhOzdIw/ABPChfRydFk8=";
  };

  nativeBuildInputs = [
    menhir
  ];

  propagatedBuildInputs = [
    dune-site
    menhirLib
    fmt
    hmap
    uutf
  ];

  # Tests fail with menhir ≥ 20260122
  #doCheck = false;

  checkInputs = [ qcheck ];

  meta = {
    description = "OCaml library providing clean and flexible parsers for input languages";
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.vbgl ];
    homepage = "https://github.com/Gbury/dolmen";
  };
})
