{
  stdenv,
  lib,
  fetchurl,
  ocaml,
  findlib,
  ocamlbuild,
  topkg,
  brr,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-note";
  version = "0.0.3";
  src = fetchurl {
    url = "https://erratique.ch/software/note/releases/note-${finalAttrs.version}.tbz";
    hash = "sha256-ZZOvCnyz7UWzFtGFI1uC0ZApzyylgZYM/HYIXGVXY2k=";
  };
  nativeBuildInputs = [
    ocaml
    findlib
    ocamlbuild
  ];
  buildInputs = [
    topkg
  ];
  inherit (topkg) buildPhase installPhase;

  propagatedBuildInputs = [ brr ];

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    homepage = "https://erratique.ch/software/note";
    description = "OCaml module for functional reactive programming";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vbgl ];
    inherit (ocaml.meta) platforms;
    broken = !(lib.versionAtLeast ocaml.version "4.08");
  };
})
