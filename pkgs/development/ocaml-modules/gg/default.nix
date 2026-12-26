{
  lib,
  stdenv,
  fetchurl,
  ocaml,
  findlib,
  topkg,
  ocamlbuild,
}:

let
  homepage = "https://erratique.ch/software/gg";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-gg";
  version = "1.0.0";

  src = fetchurl {
    url = "${homepage}/releases/gg-${finalAttrs.version}.tbz";
    hash = "sha256-kQ1nhBnTrYxeGMvaX/tZmnvmVfozO7PNt5qdMJG860g=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    ocaml
    findlib
    ocamlbuild
    topkg
  ];
  buildInputs = [ topkg ];

  inherit (topkg) buildPhase installPhase;

  __structuredAttrs = true;

  meta = {
    description = "Basic types for computer graphics in OCaml";
    longDescription = ''
      Gg is an OCaml module providing basic types for computer graphics. It
      defines types and functions for floats, vectors, points, sizes,
      matrices, quaternions, axis aligned boxes, colors, color spaces, and
      raster data.
    '';
    inherit homepage;
    inherit (ocaml.meta) platforms;
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.jirkamarsik ];
  };
})
