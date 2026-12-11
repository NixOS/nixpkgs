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
  version = "2026.12.06";
  __structuredAttrs = true;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  minimalOCamlVersion = "5.3";

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  minimalOCamlVersion = "5.3";

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src = fetchFromGitHub {
    owner = "AeneasVerif";
    repo = "charon";
    tag = "nightly-${finalAttrs.version}";
    hash = "sha256-5UTpmGmFgsDZyP0LtpBZfgGsGHpuprT27xPMeS3v/xE=";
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
