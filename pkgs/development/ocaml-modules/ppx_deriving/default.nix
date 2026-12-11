{
  lib,
  fetchurl,
  buildDunePackage,
<<<<<<< HEAD
<<<<<<< HEAD
  ocaml,
=======
<<<<<<< HEAD
  ocaml,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  ocaml,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
      "6.1.1"
=======
<<<<<<< HEAD
      "6.1.1"
=======
      "6.2.0"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      "6.2.0"
=======
      "6.1.1"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
      "6.1.1" = "sha256-yR0epeFeaSii+JR9vRNbn3ZcwOLXK+JxQnmBr801DCQ=";
=======
<<<<<<< HEAD
      "6.1.1" = "sha256-yR0epeFeaSii+JR9vRNbn3ZcwOLXK+JxQnmBr801DCQ=";
=======
      "6.2.0" = "sha256-k/1I1axSuw0O2o1PtwN4CL5X2vxZgdtOZi65FscN+bE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      "6.2.0" = "sha256-k/1I1axSuw0O2o1PtwN4CL5X2vxZgdtOZi65FscN+bE=";
=======
      "6.1.1" = "sha256-yR0epeFeaSii+JR9vRNbn3ZcwOLXK+JxQnmBr801DCQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    url = "https://github.com/ocaml-ppx/ppx_deriving/releases/download/v${finalAttrs.version}/ppx_deriving-${lib.optionalString (lib.versionOlder version "6.0") "v"}${finalAttrs.version}.${
      if lib.versionAtLeast version "6.1.1" then "tar.gz" else "tbz"
    }";
    inherit hash;
  };

  strictDeps = true;

<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    url = "https://github.com/ocaml-ppx/ppx_deriving/releases/download/${lib.optionalString (lib.versionOlder version "6.2") "v"}${finalAttrs.version}/ppx_deriving-${lib.optionalString (lib.versionOlder version "6.0") "v"}${finalAttrs.version}.tbz";
    inherit hash;
  };

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    url = "https://github.com/ocaml-ppx/ppx_deriving/releases/download/v${finalAttrs.version}/ppx_deriving-${lib.optionalString (lib.versionOlder version "6.0") "v"}${finalAttrs.version}.${
      if lib.versionAtLeast version "6.1.1" then "tar.gz" else "tbz"
    }";
    inherit hash;
  };

  strictDeps = true;

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

<<<<<<< HEAD
<<<<<<< HEAD
  doCheck = lib.versionAtLeast ocaml.version "4.08";
=======
<<<<<<< HEAD
  doCheck = lib.versionAtLeast ocaml.version "4.08";
=======
  doCheck = true;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  doCheck = true;
=======
  doCheck = lib.versionAtLeast ocaml.version "4.08";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  checkInputs = [
    (if lib.versionAtLeast version "5.2" then ounit2 else ounit)
  ];

  meta = {
    description = "Library simplifying type-driven code generation on OCaml >=4.02";
    maintainers = [ lib.maintainers.maurer ];
    license = lib.licenses.mit;
  };
})
