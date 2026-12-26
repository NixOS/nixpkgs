{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  joblib,
  llvmlite,
  numba,
  scikit-learn,
  scipy,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pynndescent";
  version = "0.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "lmcinnes";
    repo = "pynndescent";
    tag = "release-${finalAttrs.version}";
    hash = "sha256-jLK9VsuTI5AhLeS8RghGO3Fv0PnohMiGiJ36s5n+qmU=";
  };

  build-system = [ setuptools ];

  dependencies = [
    joblib
    llvmlite
    numba
    scikit-learn
    scipy
  ];

  pythonImportsCheck = [ "pynndescent" ];

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [
    # AssertionError: Arrays are not almost equal to 6 decimals
    "test_seuclidean"

    # sklearn.utils._param_validation.InvalidParameterError: The 'metric' parameter of
    # pairwise_distances must be a str among ...
    "test_binary_check"
    "test_sparse_binary_check"
  ];

  meta = {
    description = "Nearest Neighbor Descent";
    homepage = "https://github.com/lmcinnes/pynndescent";
    changelog = "https://github.com/lmcinnes/pynndescent/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ mic92 ];
  };
})
