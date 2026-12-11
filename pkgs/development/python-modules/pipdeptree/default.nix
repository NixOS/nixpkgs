{
  lib,
  buildPythonPackage,
  cargo,
  fetchFromGitHub,
  gitMinimal,
  graphviz-nox,
  hatch-fancy-pypi-readme,
  meson-python,
  meson,
  nab-index,
  nab-project,
  nab,
  ninja,
  pytest-mock,
  pytestCheckHook,
  python-sbom,
  rustPackages_1_100,
  scikit-build-core,
  setuptools-scm,
  versionCheckHook,
}:

let
  rustPackages = rustPackages_1_100;
in
buildPythonPackage (finalAttrs: {
  pname = "pipdeptree";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.2.18";
=======
<<<<<<< HEAD
  version = "4.2.18";
=======
  version = "4.2.20";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.2.20";
=======
  version = "4.2.18";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tox-dev";
    repo = "pipdeptree";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-0q1Qr6glfLrWNMCLTA9hn6vMSKDzcnKSKkRUaWqC7Yg=";
=======
<<<<<<< HEAD
    hash = "sha256-0q1Qr6glfLrWNMCLTA9hn6vMSKDzcnKSKkRUaWqC7Yg=";
=======
    hash = "sha256-5mdOv+0Q7mWG2vEDRbvASEisFJludgtff9goUjOleS0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-5mdOv+0Q7mWG2vEDRbvASEisFJludgtff9goUjOleS0=";
=======
    hash = "sha256-0q1Qr6glfLrWNMCLTA9hn6vMSKDzcnKSKkRUaWqC7Yg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoDeps = rustPackages.rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-nujj5j3hNf9B1w4w4iRWVR1D7PFOmRUIJKxHLGZeaH4=";
=======
<<<<<<< HEAD
    hash = "sha256-nujj5j3hNf9B1w4w4iRWVR1D7PFOmRUIJKxHLGZeaH4=";
=======
    hash = "sha256-IRVGJY61HXQDrnMOb9YBzUSnUuoBUyrWXScSAzpgKxk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-IRVGJY61HXQDrnMOb9YBzUSnUuoBUyrWXScSAzpgKxk=";
=======
    hash = "sha256-nujj5j3hNf9B1w4w4iRWVR1D7PFOmRUIJKxHLGZeaH4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    patchShebangs tools

    substituteInPlace pyproject.toml \
      --replace-fail "\"patchelf>=0.11; sys_platform=='linux'\"," ""
  '';

  nativeBuildInputs = [
    cargo
    rustPackages.rustc
    rustPackages.rustPlatform.cargoSetupHook
  ];

  build-system = [
    hatch-fancy-pypi-readme
    meson
    meson-python
    ninja
    python-sbom
    scikit-build-core
    setuptools-scm
  ];

  dontUseMesonConfigure = true;

  env.PIPDEPTREE_VERSION = finalAttrs.version;

  dependencies = [
    nab
    nab-index
    nab-project
  ];

  nativeCheckInputs = [
    gitMinimal
    graphviz-nox
    pytest-mock
    pytestCheckHook
    versionCheckHook
  ];

  pythonImportsCheck = [ "pipdeptree" ];

  meta = {
    description = "Command line utility to show dependency tree of packages";
    homepage = "https://github.com/tox-dev/pipdeptree";
    changelog = "https://github.com/tox-dev/pipdeptree/blob/${finalAttrs.src.rev}/docs/changelog.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      charlesbaynham
      mdaniels5757
    ];
    mainProgram = "pipdeptree";
  };
})
