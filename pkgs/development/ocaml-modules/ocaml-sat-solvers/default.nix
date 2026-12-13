{
  lib,
  fetchurl,
  buildDunePackage,
  minisat,
}:

buildDunePackage (finalAttrs: {
  pname = "ocaml-sat-solvers";
  version = "1.1";

  src = fetchurl {
    url = "https://github.com/tcsprojects/ocaml-sat-solvers/releases/download/v${finalAttrs.version}/ocaml-sat-solvers-${finalAttrs.version}.tbz";
    hash = "sha256-wq02EoW3vcrjci0FFDbFVCMepuJQTSPPoXfw3S6sAZo=";
  };

  propagatedBuildInputs = [ minisat ];

  meta = {
    homepage = "https://github.com/tcsprojects/ocaml-sat-solvers";
    description = "SAT Solvers For OCaml";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ mgttlinger ];
  };
})
