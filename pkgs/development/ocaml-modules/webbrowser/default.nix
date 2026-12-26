{
  stdenv,
  lib,
  fetchurl,
  ocaml,
  findlib,
  ocamlbuild,
  topkg,
  astring,
  bos,
  cmdliner,
  rresult,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-webbrowser";
  version = "0.6.2";
  src = fetchurl {
    url = "https://erratique.ch/software/webbrowser/releases/webbrowser-${finalAttrs.version}.tbz";
    hash = "sha256-4SYAf1Qo7aUiCp5587wO1VvjcQHP3NBXeFfAaHE/s+A=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
    ocamlbuild
    topkg
  ];
  buildInputs = [ topkg ];
  propagatedBuildInputs = [
    astring
    bos
    cmdliner
    rresult
  ];

  strictDeps = true;

  inherit (topkg) buildPhase installPhase;

  __structuredAttrs = true;

  meta = {
    description = "Open and reload URIs in browsers from OCaml";
    homepage = "https://erratique.ch/software/webbrowser";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vbgl ];
    mainProgram = "browse";
    inherit (ocaml.meta) platforms;
  };
})
