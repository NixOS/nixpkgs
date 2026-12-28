{
  lib,
  buildDunePackage,
  fetchFromGitHub,

  # propagatedBuildInputs,
  easy_logging,
  logs,
  name_matcher_parser,
  ppx_deriving,
  ppx_deriving_hash,
  unionFind,
  visitors,
  yojson,
  zarith,

  nix-update-script,
}:

buildDunePackage (finalAttrs: {
  pname = "charon";
  version = "2026.12.23";
  __structuredAttrs = true;

  minimalOCamlVersion = "5.3";

  src = fetchFromGitHub {
    owner = "AeneasVerif";
    repo = "charon";
    tag = "nightly-${finalAttrs.version}";
    hash = "sha256-DZ3FmVZruiAdssEzOPh/dydXUKD+uCQxWXZjatIyBKA=";
  };

  propagatedBuildInputs = [
    easy_logging
    logs
    name_matcher_parser
    ppx_deriving
    ppx_deriving_hash
    unionFind
    visitors
    yojson
    zarith
  ];

  # The charon-ml test suite requires pre-generated `.llbc` fixtures produced by
  # running the (Rust) charon binary, which are not part of the OCaml source
  # distribution, so the tests cannot run here.
  doCheck = false;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=unstable" ];
  };

  meta = {
    description = "Analyze Rust crates without touching compiler internals";
    homepage = "https://github.com/AeneasVerif/charon";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
      evanwporter
    ];
    platforms = lib.platforms.all;
  };
})
