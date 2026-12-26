{
  stdenv,
  lib,
  fetchFromGitHub,
  ocaml,
  findlib,
  topkg,
  ocamlbuild,
  re,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-simple-diff";
  version = "0.3";

  src = fetchFromGitHub {
    owner = "gjaldon";
    repo = "simple_diff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OaKECUBCCt9KfdRJf3HcXTUJVxKKdYtnzOHpMPOllrk=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
    ocamlbuild
    topkg
  ];
  buildInputs = [ topkg ];
  propagatedBuildInputs = [ re ];

  strictDeps = true;

  inherit (topkg) buildPhase installPhase;

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/gjaldon/simple_diff";
    description = "Simple_diff is a pure OCaml diffing algorithm";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ ulrikstrid ];
  };
})
