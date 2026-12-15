{
  lib,
  mkRocqDerivation,
  rocq-core,
  version ? null,
}:

mkRocqDerivation {
  pname = "primitive";
  owner = "peregrine-project";
  repo = "rocq-primitive";

  inherit version;
  defaultVersion =
    let
      case = case: out: { inherit case out; };
    in
    lib.switch rocq-core.rocq-version [
      (case (lib.versions.range "9.0" "9.3") "9.0.0")
    ] null;

  release."9.0.0".hash = "sha256-AGVYWIiAe/cmAffV6jDHc166yUg1zDFzUj6b1NvWyvk=";
  releaseRev = v: v;

  useDune = true;
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    dune runtest -p rocq-primitive
    runHook postCheck
  '';

  # This OCaml library has no Rocq theories for the default install phase to move.
  installPhase = ''
    runHook preInstall
    dune install --prefix="$out" --libdir="$OCAMLFIND_DESTDIR" rocq-primitive
    rm "$out/bin/axioms"
    runHook postInstall
  '';

  meta = {
    description = "OCaml library for primitive objects in code extracted from Rocq";
    maintainers = with lib.maintainers; [ womeier ];
    license = lib.licenses.lgpl21Only;
  };
}
