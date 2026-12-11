{
  lib,
  fetchFromGitHub,
  python3,
  writableTmpDirAsHomeHook,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "sigma-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.0.1";
=======
<<<<<<< HEAD
  version = "4.0.1";
=======
  version = "4.1.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.1.2";
=======
  version = "4.0.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "SigmaHQ";
    repo = "sigma-cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-vzynkLHgBiKC6hFBd8XMGypXTu3OsBZHM0/cvnwT34M=";
=======
<<<<<<< HEAD
    hash = "sha256-vzynkLHgBiKC6hFBd8XMGypXTu3OsBZHM0/cvnwT34M=";
=======
    hash = "sha256-+/pNhgiN5F4JYAcoeyGATxq7A8nEunLpTyRavuNSGwA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-+/pNhgiN5F4JYAcoeyGATxq7A8nEunLpTyRavuNSGwA=";
=======
    hash = "sha256-vzynkLHgBiKC6hFBd8XMGypXTu3OsBZHM0/cvnwT34M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pythonRelaxDeps = [ "click" ];

  build-system = with python3.pkgs; [ poetry-core ];

  dependencies = with python3.pkgs; [
    click
    colorama
    prettytable
    pysigma
    pysigma-backend-crowdstrike
    pysigma-backend-elasticsearch
    pysigma-backend-insightidr
    pysigma-backend-loki
    pysigma-backend-opensearch
    pysigma-backend-qradar
    pysigma-backend-splunk
    pysigma-pipeline-sysmon
    pysigma-pipeline-windows
  ];

  # Starting with 2.0.0 the tests wants to fetch the MITRE data
  doCheck = false;

  pythonImportsCheck = [ "sigma.cli" ];

  meta = {
    description = "Sigma command line interface";
    homepage = "https://github.com/SigmaHQ/sigma-cli";
    changelog = "https://github.com/SigmaHQ/sigma-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "sigma";
  };
})
