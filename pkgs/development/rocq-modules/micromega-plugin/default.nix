{
  lib,
  mkRocqDerivation,
  rocq-core,
  version ? null,
}:

mkRocqDerivation {
  pname = "micromega-plugin";
<<<<<<< HEAD
<<<<<<< HEAD
  owner = "rocq-community";
=======
<<<<<<< HEAD
  owner = "rocq-community";
=======
  owner = "rocq-prover";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  owner = "rocq-prover";
=======
  owner = "rocq-community";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  inherit version;
  defaultVersion =
    let
      case = case: out: { inherit case out; };
    in
    with lib.versions;
    lib.switch rocq-core.rocq-version [
      (case (range "9.0" "9.3") "1.1.2")
      (case (range "9.0" "9.3") "1.1.1")
      (case (range "9.0" "9.2") "1.1.0")
    ] null;

  release = {
    "1.1.2".hash = "sha256-S8sdp4hgW/YoTLC46saQubUr0KBUjaDjxIXxB5XAcPE=";
    "1.1.1".hash = "sha256-TIUbrMRoPkLx3QcBGTAEdnzqt4HcKOHaQwJWUtBXUQA=";
    "1.1.0".hash = "sha256-CWMbGErC5bu20Yu9eskgslLkzmSof6klNlOYEkQjUjc=";
  };
  releaseRev = v: "v${v}";

  mlPlugin = true;
  useDune = true;

  nativeBuildInputs = [
    rocq-core.ocamlPackages.ppx_optcomp
  ];

  propagatedBuildInputs = [
    rocq-core.ocamlPackages.findlib
  ];

  configurePhase = ''
    patchShebangs etc/with-rocq-wrap.sh
  '';

  buildPhase = ''
    etc/with-rocq-wrap.sh dune build -p rocq-micromega-plugin @install ''${enableParallelBuilding:+-j $NIX_BUILD_CORES}
  '';

  installPhase = ''
    etc/with-rocq-wrap.sh dune install --root . rocq-micromega-plugin --prefix=$out --libdir $OCAMLFIND_DESTDIR
    mkdir $out/lib/coq/
    mv $OCAMLFIND_DESTDIR/coq $out/lib/coq/${rocq-core.rocq-version}
  '';

  meta = {
    description = "Plugin for (semi)decision procedures for arithmetic.";
    license = lib.licenses.lgpl21;
  };
}
