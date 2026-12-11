{
  lib,
  fetchFromGitHub,
  gitMinimal,
  python3Packages,
}:

let
  pythonPackages = python3Packages.overrideScope (
    self: super: {
      pytest-randomly = super.pytest-randomly.overridePythonAttrs {
        doCheck = false;
      };
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "quark-engine";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.11.1";
=======
<<<<<<< HEAD
  version = "26.11.1";
=======
  version = "26.12.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.12.1";
=======
  version = "26.11.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ev-flow";
    repo = "quark-engine";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-EtTlhRQf+aLG0odF4/+l8vd8vzL/GP+ltIA8aMPPL9c=";
=======
<<<<<<< HEAD
    hash = "sha256-EtTlhRQf+aLG0odF4/+l8vd8vzL/GP+ltIA8aMPPL9c=";
=======
    hash = "sha256-edIfo+5r0itcBhTFZgsJiV36CbB1rRnMaSjJdHQ/syw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-edIfo+5r0itcBhTFZgsJiV36CbB1rRnMaSjJdHQ/syw=";
=======
    hash = "sha256-EtTlhRQf+aLG0odF4/+l8vd8vzL/GP+ltIA8aMPPL9c=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pythonRelaxDeps = [
    "androguard"
    "pathvalidate"
    "r2pipe"
  ];

  build-system = with pythonPackages; [ setuptools ];

  dependencies = with pythonPackages; [
    androguard
    click
    colorama
    dextrace
    gitMinimal
    graphviz
    pandas
    pathvalidate
    plotly
    prettytable
    prompt-toolkit
    r2pipe
    rzpipe
    setuptools
    tqdm
  ];

  # Project has no tests
  doCheck = false;

  pythonImportsCheck = [ "quark" ];

  meta = {
    description = "Android malware (analysis and scoring) system";
    homepage = "https://quark-engine.readthedocs.io/";
    changelog = "https://github.com/ev-flow/quark-engine/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ fab ];
  };
})
