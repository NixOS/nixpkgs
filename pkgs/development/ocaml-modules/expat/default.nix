{
  stdenv,
  lib,
  fetchFromGitHub,
  expat,
  ocaml,
  findlib,
  ounit,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-expat";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "whitequark";
    repo = "ocaml-expat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eDA6MUcztaI+fpunWBdanNnPo9Y5gvbj/ViVcxYYEBg=";
  };

  prePatch = ''
    substituteInPlace Makefile --replace-fail "gcc" "\$(CC)"
  '';

  nativeBuildInputs = [
    ocaml
    findlib
  ];
  buildInputs = [ expat ];

  strictDeps = true;

  doCheck = true;
  checkTarget = "testall";
  checkInputs = [ ounit ];

  createFindlibDestdir = true;

  __structuredAttrs = true;

  meta = {
    description = "OCaml wrapper for the Expat XML parsing library";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.vbgl ];
    inherit (finalAttrs.src.meta) homepage;
    inherit (ocaml.meta) platforms;
  };
})
