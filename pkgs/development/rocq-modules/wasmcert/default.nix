{
  lib,
  mkCoqDerivation,
  callPackage,
  coq,
  flocq,
  parseque,
  mathcomp-boot,
  compcert,
  ExtLib,
  version ? null,
}:

mkCoqDerivation {
  pname = "wasm";
  repo = "WasmCert-Coq";
  owner = "WasmCert";

  inherit version;
  defaultVersion =
    let
      case = coq: mc: out: {
        cases = [
          coq
          mc
        ];
        inherit out;
      };
    in
    lib.switch
      [ coq.coq-version mathcomp-boot.version ]
      [
        (case (lib.versions.range "9.2" "9.2") (lib.versions.range "2.4" "2.6") "2.2.2") # wasmcert 2.2.2 also supports Rocq 9.1 but would break CertiRocq
        (case (lib.versions.range "8.20" "9.1") (lib.versions.range "2.4" "2.5") "2.2.0")
      ]
      null;

  release."2.1.0".hash = "sha256-k094mxDLLeelYP+ABm+dm6Y5YrachrbhNeZhfwLHNRo=";
  release."2.2.0".hash = "sha256-GsfNpXgCG6XGqDE+bekzwZsWIHyjDTzWRuNnjCtS/88=";
  release."2.2.1".hash = "sha256-RtJXfaX/04+BuMWjnq6PKOyNm5Ed5v/ZP71C9Q8iSVk=";
  release."2.2.2".hash = "sha256-uK4Fbl6t3W6PJNZupJFDdRzmdLpg7gI7Y4YdxhXTTcw=";

  mlPlugin = true;
  useDune = true;

  propagatedBuildInputs = [
    ExtLib
    mathcomp-boot
    parseque
    flocq
    compcert
  ];

  buildInputs = [
    coq.ocamlPackages.mdx
    coq.ocamlPackages.linenoise
    coq.ocamlPackages.wasm
  ];

  releaseRev = v: "v${v}";

  passthru.tests.HelloWorld = callPackage ./test.nix { };

  meta = {
    description = "Wasm mechanisation in Coq/Rocq";
    maintainers = with lib.maintainers; [ womeier ];
    license = lib.licenses.mit;
  };
}
