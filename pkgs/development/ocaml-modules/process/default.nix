{
  stdenv,
  lib,
  fetchFromGitHub,
  ocaml,
  findlib,
  ocamlbuild,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-process";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "dsheets";
    repo = "ocaml-process";
    tag = finalAttrs.version;
    hash = "sha256-S7FWE1TAVBlmAqOW/nwDIZ2TN6QIytQSwOylXKBqNFQ=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
    ocamlbuild
  ];
  strictDeps = true;

  createFindlibDestdir = true;

  __structuredAttrs = true;

  meta = {
    description = "Easy process control in OCaml";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vbgl ];
    inherit (finalAttrs.src.meta) homepage;
    inherit (ocaml.meta) platforms;
  };
})
