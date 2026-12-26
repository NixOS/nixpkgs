{
  lib,
  buildDunePackage,
  fetchFromGitHub,

  flint-c,
  zarith,
  ctypes,
  dune-configurator,
  camlid,
  dune-site,
}:

buildDunePackage (finalAttrs: {
  pname = "flint";
  version = "0.5.0";

  __structuredAttrs = true;

  minimalOCamlVersion = "4.14";

  src = fetchFromGitHub {
    owner = "bobot";
    repo = "ocaml-flint";
    tag = finalAttrs.version;
    hash = "sha256-YYVQop5AijTzG4Pf31FsUT/jvlzOhvjpLQOv7je6IB8=";
  };

  dontConfigure = true; # ./configure directory

  propagatedBuildInputs = [
    flint-c
    zarith
    ctypes
    dune-configurator
    camlid
  ];

  checkInputs = [
    dune-site
  ];

  doCheck = true;

  meta = {
    description = "OCaml stubs for Flint2, Arb, Antic, Calcium";
    homepage = "https://github.com/bobot/ocaml-flint";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [ luc65r ];
  };
})
