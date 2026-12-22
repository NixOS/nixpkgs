{
  lib,
  stdenv,
  fetchFromGitHub,
  ocaml,
  findlib,
  opaline,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "afl-persistent";
  version = "1.3";
  name = "ocaml${ocaml.version}-${finalAttrs.pname}-${finalAttrs.version}";

  src = fetchFromGitHub {
    owner = "stedolan";
    repo = "ocaml-afl-persistent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MVSFB2/8NaXmdXPbpULLTMpIv8p+v9GsyI5ytoVu3hs=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    ocaml
    findlib
  ];

  # don't run tests in buildPhase
  # don't overwrite test binary
  postPatch = ''
    sed -i 's/ && \.\/test$//' build.sh
    sed -i '/^ocamlopt.*test.ml -o test$/ s/$/2/' build.sh
    patchShebangs build.sh
  '';

  buildPhase = "./build.sh";
  installPhase = ''
    ${opaline}/bin/opaline -prefix $out -libdir $out/lib/ocaml/${ocaml.version}/site-lib/ afl-persistent.install
  '';

  doCheck = true;
  checkPhase = "./_build/test && ./_build/test2";

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/stedolan/ocaml-afl-persistent";
    description = "Persistent-mode afl-fuzz for ocaml";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.sternenseemann ];
  };
})
