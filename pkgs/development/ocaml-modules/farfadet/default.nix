{
  stdenv,
  lib,
  fetchurl,
  ocaml,
  findlib,
  ocamlbuild,
  topkg,
  faraday,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-farfadet";
  version = "0.3";

  src = fetchurl {
    url = "https://github.com/oklm-wsh/Farfadet/releases/download/v${finalAttrs.version}/farfadet-${finalAttrs.version}.tbz";
    hash = "sha256-UmSabx/zRA1Oh5JcA0aNKeLNtjVT368VsaDzC651ilo=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
    ocamlbuild
    topkg
  ];
  buildInputs = [ topkg ];

  propagatedBuildInputs = [ faraday ];

  strictDeps = true;

  inherit (topkg) buildPhase installPhase;

  __structuredAttrs = true;

  meta = {
    description = "Printf-like for Faraday library";
    homepage = "https://github.com/oklm-wsh/Farfadet";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.vbgl ];
    inherit (ocaml.meta) platforms;
  };
})
