{
  lib,
  buildDunePackage,
  fetchurl,
  hevea,
  zarith,
  dune-configurator,
  stdlib-shims,
  ppx_deriving_yojson,
  yojson,
  findlib,
  cppo,
  gcc,
  perl,
  makeWrapper,
  versionCheckHook,
}:

buildDunePackage (finalAttrs: {
  pname = "goblint-cil";
  version = "2.2.1";

  minimalOCamlVersion = "4.12";
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/goblint/cil/releases/download/${finalAttrs.version}/goblint-cil-${finalAttrs.version}.tbz";
    hash = "sha256-wfq1wg7tc7LwIMBYta6IL8MUZdEztaBtxjuBFNik+ZE=";
  };

  nativeBuildInputs = [
    hevea
    cppo
    gcc
    makeWrapper
  ];

  propagatedBuildInputs = [
    zarith
    dune-configurator
    stdlib-shims
    ppx_deriving_yojson
    yojson
    findlib
    perl
  ];

  # Currently broken, doesn't properly pass all tests, fails with many compile errors
  # Need to properly investigate, may be how it calls the wrapped gcc/whether
  # cilly.native needs to be wrapped like a compiler itself
  doCheck = false;

  postInstall = ''
    substituteInPlace $out/bin/cilly --replace-fail \
      '$FindBin::RealBin/../lib/perl5' \
      "''${OCAMLFIND_DESTDIR}perl5"
    substituteInPlace $OCAMLFIND_DESTDIR/perl5/App/Cilly/CilConfig.pm \
      --replace-fail "gcc" "${lib.getExe gcc}"
  '';

  propagatedBuildOutputs = [ ];

  postFixup = ''
    wrapProgram $out/bin/cilly.native \
      --prefix OCAMLPATH : $OCAMLPATH \
      --prefix OCAMLPATH : $OCAMLFIND_DESTDIR
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Front-end for the C programming language that facilitates program analysis and transformation";
    homepage = "https://goblint.github.io/cil/";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.sempiternal-aurora ];
    mainProgram = "cilly";
  };
})
