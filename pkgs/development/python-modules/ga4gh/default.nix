{
  buildPythonPackage,
  fetchFromGitHub,
  setuptools-scm,
  setuptools,
  pydantic,
  bioutils,
  requests,
  canonicaljson,
  psycopg2-binary,
  dill,
  pysam,
  enableExtra ? true,
  click,
  biocommons-seqrepo,
  hgvs,
  pyyaml,
  lib,
  libpq,
}:
buildPythonPackage (finalAttrs: {
  pname = "ga4gh.vrs";
  version = "2.3.3";

  src = fetchFromGitHub {
    owner = "ga4gh";
    repo = "vrs-python";
    tag = finalAttrs.version;
    hash = "sha256-6ULUSnrJmIo6ne4cCNAgZDKcGSsffUhKXZ0/5RjbSAA=";
  };

  pyproject = true;

  build-system = [
    setuptools
    setuptools-scm
  ];

  nativeBuildInputs = [
    libpq
  ];

  dependencies = [
    pydantic
    bioutils
    requests
    canonicaljson
  ]
  ++ lib.optionals enableExtra [
    psycopg2-binary
    dill
    pysam
    click
    biocommons-seqrepo
    hgvs
    pyyaml
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  pythonCheckImports = [ "ga4gh.vrs" ];
=======
<<<<<<< HEAD
  pythonCheckImports = [ "ga4gh.vrs" ];
=======
  pythonImportsCheck = [ "ga4gh.vrs" ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pythonImportsCheck = [ "ga4gh.vrs" ];
=======
  pythonCheckImports = [ "ga4gh.vrs" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    changelog = "https://github.com/ga4gh/vrs-python/releases/tag/${finalAttrs.src.tag}";
    description = "GA4GH Variation Representation Python Implementation";
    homepage = "https://github.com/ga4gh/vrs";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ rub-br ];
  };
})
