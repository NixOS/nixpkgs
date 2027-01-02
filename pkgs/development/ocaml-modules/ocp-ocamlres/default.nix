{
  stdenv,
  lib,
  fetchFromGitHub,
  ocaml,
  findlib,
  astring,
  pprint,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-ocp-ocamlres";
  version = "0.4";
  src = fetchFromGitHub {
    owner = "OCamlPro";
    repo = "ocp-ocamlres";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1mbM9L7y51RUnU4UE/0mTgn6Noj9ea4+tPNDjGTmrmo=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
  ];
  buildInputs = [
    astring
    pprint
  ];

  strictDeps = true;

  createFindlibDestdir = true;

  installFlags = [ "BINDIR=$(out)/bin" ];
  preInstall = "mkdir -p $out/bin";

  __structuredAttrs = true;

  meta = {
    description = "Simple tool and library to embed files and directories inside OCaml executables";
    homepage = "https://www.typerex.org/ocp-ocamlres.html";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.vbgl ];
    mainProgram = "ocp-ocamlres";
    inherit (ocaml.meta) platforms;
  };
})
