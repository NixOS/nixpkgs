{
  buildDunePackage,
  charon,
  # propagatedBuildInputs,
  easy_logging,
  name_matcher_parser,
  ppx_deriving,
  unionFind,
  visitors,
  yojson,
}:
buildDunePackage (finalAttrs: {
  inherit (charon)
    pname
    version
    src
    meta
    ;

  __structuredAttrs = true;

  propagatedBuildInputs = [
    easy_logging
    name_matcher_parser
    ppx_deriving
    unionFind
    visitors
    yojson
  ];

  # The charon-ml test suite requires pre-generated `.llbc` fixtures produced by
  # running the (Rust) charon binary, which are not part of the OCaml source
  # distribution, so the tests cannot run here.
  doCheck = false;
})
