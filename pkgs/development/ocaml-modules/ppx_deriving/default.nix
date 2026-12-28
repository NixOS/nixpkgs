{
  lib,
  fetchurl,
  buildDunePackage,
  findlib,
  cppo,
  ppxlib,
  ppx_derivers,
  result,
  ounit,
  ounit2,
  ocaml-migrate-parsetree,
  version ?
    if lib.versionAtLeast ppxlib.version "0.36" then
      "6.2.0"
    else if lib.versionAtLeast ppxlib.version "0.32" then
      "6.0.3"
    else if lib.versionAtLeast ppxlib.version "0.20" then
      "5.2.1"
    else if lib.versionAtLeast ppxlib.version "0.15" then
      "5.1"
    else
      "5.0",
}:

let
  hash =
    {
      "6.2.0" = "sha256-k/1I1axSuw0O2o1PtwN4CL5X2vxZgdtOZi65FscN+bE=";
      "6.0.3" = "sha256-N0qpezLF4BwJqXgQpIv6IYwhO1tknkRSEBRVrBnJSm0=";
      "5.2.1" = "sha256:11h75dsbv3rs03pl67hdd3lbim7wjzh257ij9c75fcknbfr5ysz9";
      "5.1" = "sha256:1i64fd7qrfzbam5hfbl01r0sx4iihsahcwqj13smmrjlnwi3nkxh";
      "5.0" = "sha256:0fkzrn4pdyvf1kl0nwvhqidq01pnq3ql8zk1jd56hb0cxaw851w3";
    }
    ."${version}";
in

buildDunePackage (finalAttrs: {
  pname = "ppx_deriving";
  inherit version;

  src = fetchurl {
    url = "https://github.com/ocaml-ppx/ppx_deriving/releases/download/${lib.optionalString (lib.versionOlder version "6.2") "v"}${finalAttrs.version}/ppx_deriving-${lib.optionalString (lib.versionOlder version "6.0") "v"}${finalAttrs.version}.tbz";
    inherit hash;
  };

  nativeBuildInputs = [ cppo ];
  buildInputs = [
    findlib
  ];
  propagatedBuildInputs =
    lib.optional (lib.versionOlder version "5.2") ocaml-migrate-parsetree
    ++ [
      ppx_derivers
      ppxlib
    ]
    ++ lib.optional (lib.versionOlder version "6.0") result;

  doCheck = true;
  checkInputs = [
    (if lib.versionAtLeast version "5.2" then ounit2 else ounit)
  ];

  meta = {
    description = "Library simplifying type-driven code generation on OCaml >=4.02";
    maintainers = [ lib.maintainers.maurer ];
    license = lib.licenses.mit;
  };
})
