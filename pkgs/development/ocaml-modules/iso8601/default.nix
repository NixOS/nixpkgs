{
  stdenv,
  lib,
  fetchFromGitHub,
  ocaml,
  findlib,
  ocamlbuild,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml-iso8601";
  version = "0.2.5";

  src = fetchFromGitHub {
    owner = "sagotch";
    repo = "ISO8601.ml";
    tag = finalAttrs.version;
    hash = "sha256-QWjZ+2AjvXnnRVenbyCG/hSjfW53bHiftQUtWpK/7I8=";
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
    homepage = "https://ocaml-community.github.io/ISO8601.ml/";
    description = "ISO 8601 and RFC 3999 date parsing for OCaml";
    license = lib.licenses.mit;
    platforms = ocaml.meta.platforms or [ ];
    maintainers = with lib.maintainers; [ vbgl ];
  };
})
