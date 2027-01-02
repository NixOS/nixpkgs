{
  lib,
  leanPackages,
  fetchFromGitHub,
  fetchpatch,
}:

leanPackages.buildLakePackage {
  pname = "lean4lean";
  version = "0-unstable-2026-11-20";

  isLibrary = false;

  src = fetchFromGitHub {
    # https://arena.lean-lang.org/checker/lean4lean/
    owner = "digama0";
    repo = "lean4lean";
    rev = "932afa1419f8c9f21717cb01578cdd4d709df6be";
    hash = "sha256-cGLV2rbX1NPpqxRkrCflgoerz0SspfnBtZ1dXn2HwAk=";
  };

  patches = [
    ./lean-4.37.patch

    # TODO: consider upstreaming these
    ./minimal-init.patch
    ./no-lean4export.patch
    (fetchpatch {
      name = "shrink-executable.patch";
      url = "https://github.com/Kha/lean4lean/commit/62347c15f354a43f58b92dad0c58cd4670d78b49.patch";
      hash = "sha256-eytRqPCOdBRq4/FWTb2pdafF7V7O7l5Q8G7KRXj20HE=";
    })
  ];

  leanDeps = with leanPackages; [
    batteries
  ];

  buildTargets = [ "lean4lean" ];

  meta = {
    description = "Lean 4 kernel / 'external checker' written in Lean 4";
    license = lib.licenses.asl20;
    homepage = "https://github.com/digama0/lean4lean";
    maintainers = with lib.maintainers; [
      alejo7797
      stephen-huan
    ];
  };
}
