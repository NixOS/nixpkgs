{
  lib,
  fetchurl,
  buildDunePackage,
  cppo,
  ppxlib,
  ppx_deriving,
  ounit2,
}:

let
  param =
    if lib.versionAtLeast ppxlib.version "0.36" then
      {
        version = "0.1.5";
        hash = "sha256-zpHpRd54yzMvVb5C5buMXnW8LhP3L4LE2rTkWwmaaU8=";
      }
    else
      {
        version = "0.1.2";
        hash = "sha256-ss3OALD+9Dm5wtwgvQ0SSL7Cu0xWumwKmLBKPDh4Fa8=";
      };
in

buildDunePackage (finalAttrs: {
  pname = "ppx_deriving_hash";
  inherit (param) version;

  src = fetchurl {
    url = "https://github.com/sim642/ppx_deriving_hash/releases/download/${finalAttrs.version}/ppx_deriving_hash-${finalAttrs.version}.tbz";
    inherit (param) hash;
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # OCaml 5.5 allocates in these two polymorphic recursive list tests.
  postPatch = lib.optionalString (lib.versionAtLeast finalAttrs.version "0.1.4") ''
    sed -i '/"list2" >::/i #if OCAML_VERSION < (5, 5, 0) || OCAML_VERSION >= (5, 6, 0)' test/alloc.ml
    sed -i '/"list2" >::/a #endif' test/alloc.ml
    sed -i '/"list" >::/i #if OCAML_VERSION < (5, 5, 0) || OCAML_VERSION >= (5, 6, 0)' test/giltho/alloc.ml
    sed -i '/"list" >::/a #endif' test/giltho/alloc.ml
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  propagatedBuildInputs = [
    ppxlib
    ppx_deriving
  ];

  # The test suite only exists since 0.1.4.
  doCheck = lib.versionAtLeast finalAttrs.version "0.1.4";
  nativeCheckInputs = [ cppo ];
  checkInputs = [ ounit2 ];

  meta = {
    homepage = "https://github.com/sim642/ppx_deriving_hash";
    description = "OCaml PPX deriver for standard hash functions without extra dependencies";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ niols ];
  };
})
