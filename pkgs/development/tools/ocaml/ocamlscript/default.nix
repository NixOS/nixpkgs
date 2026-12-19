{
  lib,
  stdenv,
  fetchFromGitHub,
  ocaml,
  findlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-ocamlscript";
  version = "3.0.0";

  src = fetchFromGitHub {
    owner = "mjambon";
    repo = "ocamlscript";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256:10xz8jknlmcgnf233nahd04q98ijnxpijhpvb8hl7sv94dgkvpql";
  };

  nativeBuildInputs = [
    ocaml
    findlib
  ];

  strictDeps = true;

  patches = [ ./Makefile.patch ];

  buildFlags = [ "PREFIX=$(out)" ];
  installFlags = [ "PREFIX=$(out)" ];

  preInstall = "mkdir -p $out/bin";
  createFindlibDestdir = true;

  __structuredAttrs = true;

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    license = lib.licenses.boost;
    inherit (ocaml.meta) platforms;
    description = "Natively-compiled OCaml scripts";
    maintainers = [ lib.maintainers.vbgl ];
    mainProgram = "ocamlscript";
    broken = !(lib.versionAtLeast ocaml.version "4.08");
  };
})
