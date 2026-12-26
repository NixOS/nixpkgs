{
  lib,
  mkCoqDerivation,
  coq,
  mathcomp-boot,
  stdlib,
  version ? null,
}:

mkCoqDerivation {
  pname = "autosubst";

  releaseRev = v: "v${v}";

  release."1.7".hash = "sha256-qoyteQ5W2Noxf12uACOVeHhPLvgmTzrvEo6Ts+FKTGI=";
  release."1.8".hash = "sha256-n0lD8D+tjqkDDjFiE4CggxczOPS5TkEnxpB3zEwWZ2I=";
  release."1.9".hash = "sha256-XiLZjMc+1iwRGOstfLm/WQRF6FTdX6oJr5urn3wmLlA=";
  release."1.10".hash = "sha256-HmCm1HUAeXtK1pcim2hF2nTPAOwPkqceUA+UAhc0N5w=";

  inherit version;
  defaultVersion =
    let
      case = case: out: { inherit case out; };
    in
    with lib.versions;
    lib.switch coq.coq-version [
      (case (range "9.0" "9.3") "1.10")
      (case (range "8.14" "9.1") "1.9")
      (case (range "8.14" "8.18") "1.8")
      (case (range "8.10" "8.13") "1.7")
    ] null;

  propagatedBuildInputs = [
    mathcomp-boot
    stdlib
  ];

  meta = {
    homepage = "https://www.ps.uni-saarland.de/autosubst/";
    description = "Automation for de Bruijn syntax and substitution in Coq";
    maintainers = with lib.maintainers; [
      siraben
      jwiegley
    ];
    license = lib.licenses.mit;
  };
}
