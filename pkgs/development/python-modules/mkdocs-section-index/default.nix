{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  mkdocs,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # Build system
  hatchling,

  # Dependencies
  mkdocs,
  properdocs,

  # Tests
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  mkdocs,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pytestCheckHook,
  mechanicalsoup,
  testfixtures,
  pytest-golden,
  mkdocs-material,
}:

buildPythonPackage (finalAttrs: {
  pname = "mkdocs-section-index";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.3.10";
  pyproject = true;
=======
<<<<<<< HEAD
  version = "0.3.10";
  pyproject = true;
=======
  version = "0.3.12";
  pyproject = true;
  __darwinAllowLocalNetworking = true;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.3.12";
  pyproject = true;
  __darwinAllowLocalNetworking = true;
=======
  version = "0.3.10";
  pyproject = true;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "oprypin";
    repo = "mkdocs-section-index";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-cw/a17xliK68vStC20f+IHI3nQl1/s/lIIj1tyQJti0=";
=======
<<<<<<< HEAD
    hash = "sha256-cw/a17xliK68vStC20f+IHI3nQl1/s/lIIj1tyQJti0=";
=======
    hash = "sha256-gQ3hOEwds8isv96J3dp9iTPJ737z0z8R7Cgxa71tjXw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-gQ3hOEwds8isv96J3dp9iTPJ737z0z8R7Cgxa71tjXw=";
=======
    hash = "sha256-cw/a17xliK68vStC20f+IHI3nQl1/s/lIIj1tyQJti0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    mkdocs
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    properdocs
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    properdocs
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  pythonImportsCheck = [
    "mkdocs_section_index"
  ];

  nativeCheckInputs = [
    pytestCheckHook
    mechanicalsoup
    testfixtures
    pytest-golden
    mkdocs-material
  ];

  meta = {
    description = "MkDocs plugin to allow clickable sections that lead to an index page";
    homepage = "https://github.com/oprypin/mkdocs-section-index";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drupol ];
  };
})
