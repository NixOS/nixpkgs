{
  stdenv,
  lib,
  fetchFromGitHub,
  ocaml,
  findlib,
  withStatic ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.6";
  pname = "ocaml${ocaml.version}-num";
  src = fetchFromGitHub {
    owner = "ocaml";
    repo = "num";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JWn0WBsbKpiUlxRDaXmwXVbL2WhqQIDrXiZk1aXeEtQ=";
  };

  patches = lib.optional withStatic ./enable-static.patch;

  postPatch = ''
    substituteInPlace num.opam --replace-fail '1.7~dev' "${finalAttrs.version}"
    substituteInPlace src/Makefile --replace-fail "cp META.num META" "mv META.num META"
  '';

  nativeBuildInputs = [
    ocaml
    findlib
  ];

  strictDeps = true;

  env = lib.optionalAttrs (lib.versions.majorMinor ocaml.version == "4.06") {
    NIX_CFLAGS_COMPILE = "-fcommon";
  };

  createFindlibDestdir = true;

  installTargets = "findlib-install";

  __structuredAttrs = true;

  meta = {
    description = "Legacy Num library for arbitrary-precision integer and rational arithmetic";
    license = lib.licenses.lgpl21;
    inherit (ocaml.meta) platforms;
    inherit (finalAttrs.src.meta) homepage;
  };
})
