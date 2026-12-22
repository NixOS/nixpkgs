{
  stdenv,
  lib,
  fetchurl,
  findlib,
  ocaml,
  ocamlbuild,
  topkg,
}:

let
  minimumSupportedOcamlVersion = "4.02.0";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hmap";
  version = "0.8.1";
  name = "ocaml${ocaml.version}-${finalAttrs.pname}-${finalAttrs.version}";

  src = fetchurl {
    url = "https://erratique.ch/software/hmap/releases/hmap-${finalAttrs.version}.tbz";
    hash = "sha256-agDbGxK29V4bJBnyBv37qmaeFLUcePisPP+gpYiXvoM=";
  };

  nativeBuildInputs = [
    ocaml
    ocamlbuild
    findlib
    topkg
  ];
  buildInputs = [ topkg ];

  strictDeps = true;

  inherit (topkg) installPhase;

  buildPhase = "${topkg.run} build --tests true";

  doCheck = true;

  checkPhase = "${topkg.run} test";

  __structuredAttrs = true;

  meta = {
    description = "Heterogeneous value maps for OCaml";
    homepage = "https://erratique.ch/software/hmap";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.pmahoney ];
    broken = !(lib.versionOlder minimumSupportedOcamlVersion ocaml.version);
  };
})
