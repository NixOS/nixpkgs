{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatch-fancy-pypi-readme,
  hatchling,
  pyyaml,

  # dependencies
  awkward-cpp,
  fsspec,
  numpy,
  packaging,

  # tests
  lark,
  numba,
  numexpr,
  pandas,
  pyarrow,
  pytest-xdist,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "awkward";
  version = "2.16.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scikit-hep";
    repo = "awkward";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jL+n6FetGkyu0rg95CrYQ7UisObuz9J/claYxUp2CxM=";
  };

  build-system = [
    hatch-fancy-pypi-readme
    hatchling
    pyyaml
  ];

  # The CUDA signature table is generated rather than tracked in the Git repository.
  preBuild = ''
    python dev/generate-kernel-signatures.py
  '';

  dependencies = [
    awkward-cpp
    fsspec
    numpy
    packaging
  ];

  dontUseCmakeConfigure = true;

  pythonImportsCheck = [ "awkward" ];

  nativeCheckInputs = [
    fsspec
    lark
    numba
    numexpr
    pandas
    pyarrow
    pyyaml
    pytest-xdist
    pytestCheckHook
  ];

  disabledTestPaths = [
    # Need to be run on a GPU platform.
    "tests-cuda/*"
  ];

  meta = {
    description = "Manipulate JSON-like data with NumPy-like idioms";
    homepage = "https://github.com/scikit-hep/awkward";
    changelog = "https://github.com/scikit-hep/awkward/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ veprbl ];
  };
})
