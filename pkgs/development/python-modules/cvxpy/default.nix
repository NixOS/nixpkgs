{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  numpy,
  pybind11,
  setuptools,
  setuptools-scm,

  # dependencies
  clarabel,
  highspy,
  osqp,
  qdldl,
  scipy,
  scs,
  sparsediffpy,

  # optional-dependencies
  cvxopt,

  # tests
  hypothesis,
  pytestCheckHook,

  useOpenmp ? (!stdenv.hostPlatform.isDarwin),
}:

buildPythonPackage (finalAttrs: {
  pname = "cvxpy";
  version = "1.10.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cvxpy";
    repo = "cvxpy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-E+TxZ9TKkU3jqtII3JqujdT9BsNoycC5TKJMPF39pK8=";
  };

  postPatch =
    # too tight tolerance in tests (AssertionError)
    ''
      substituteInPlace cvxpy/tests/test_constant_atoms.py \
        --replace-fail \
          "CLARABEL: 1e-7," \
          "CLARABEL: 1e-6,"
    '';

  build-system = [
    numpy
    pybind11
    setuptools
    setuptools-scm
  ];

  # setuptools-scm derives the version from git metadata, which fetchFromGitHub does not keep
  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  pythonRelaxDeps = [
    "sparsediffpy"
  ];
  dependencies = [
    clarabel
    highspy
    numpy
    osqp
    qdldl
    scipy
    scs
    sparsediffpy
  ];

  optional-dependencies = {
    CVXOPT = [ cvxopt ];
    GLPK = [ cvxopt ];
    GLPK_MI = [ cvxopt ];
  };

  nativeCheckInputs = [
    hypothesis
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # Required flags from https://github.com/cvxpy/cvxpy/releases/tag/v1.1.11
  preBuild = lib.optionalString useOpenmp ''
    export CFLAGS="-fopenmp"
    export LDFLAGS="-lgomp"
  '';

  # The unpacked sources shadow the installed extension module
  preCheck = ''
    rm cvxpy/__init__.py
  '';

  enabledTestPaths = [ "cvxpy" ];

  disabledTests = [
    # Numerical assertions failing
    "test_oprelcone_1_m1_k3_real"
    "test_oprelcone_1_m3_k1_real"
    "test_oprelcone_1_m4_k4_real"

    # Disable the slowest benchmarking tests, cuts test time in half
    "test_tv_inpainting"
    "test_diffcp_sdp_example"
    "test_huber"
    "test_partial_problem"

    # cvxpy.error.SolverError: Solver 'CVXOPT' failed. Try another solver, or solve with verbose=True for more information.
    # https://github.com/cvxpy/cvxpy/issues/1588
    "test_oprelcone_1_m1_k3_complex"
    "test_oprelcone_1_m3_k1_complex"
    "test_oprelcone_2"
  ];

  pythonImportsCheck = [ "cvxpy" ];

  meta = {
    description = "Domain-specific language for modeling convex optimization problems in Python";
    homepage = "https://www.cvxpy.org/";
    downloadPage = "https://github.com/cvxpy/cvxpy//releases";
    changelog = "https://github.com/cvxpy/cvxpy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.GaetanLepage ];
  };
})
