{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  pythonAtLeast,

  # build-system
  setuptools,
  cython,
  versioneer,

  # dependencies
  cons,
  etuples,
  filelock,
  logical-unification,
  minikanren,
  numba,
  numpy,
  scipy,

  # tests
  jax,
  jaxlib,
  pytest-benchmark,
  pytest-mock,
  pytestCheckHook,
  writableTmpDirAsHomeHook,

  # passthru
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytensor";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.3.8";
=======
<<<<<<< HEAD
  version = "3.3.8";
=======
  version = "3.4.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.4.1";
=======
  version = "3.3.8";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pymc-devs";
    repo = "pytensor";
    tag = "rel-${finalAttrs.version}";
    postFetch = ''
      sed -i 's/git_refnames = "[^"]*"/git_refnames = " (tag: ${finalAttrs.src.tag})"/' $out/pytensor/_version.py
    '';
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-gAFBjNcKQkKnAwqnNWILgKU7PvXmb6tOQQ/eKN7OuSE=";
=======
<<<<<<< HEAD
    hash = "sha256-gAFBjNcKQkKnAwqnNWILgKU7PvXmb6tOQQ/eKN7OuSE=";
=======
    hash = "sha256-I9JcZNlwtq5enWbWmkbMbYfzmM9kqaJscaOkqn6l070=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-I9JcZNlwtq5enWbWmkbMbYfzmM9kqaJscaOkqn6l070=";
=======
    hash = "sha256-gAFBjNcKQkKnAwqnNWILgKU7PvXmb6tOQQ/eKN7OuSE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
    cython
    versioneer
  ];

  dependencies = [
    cons
    etuples
    filelock
    logical-unification
    minikanren
    numba
    numpy
    scipy
    setuptools
  ];

  # `tensorflow-probability` is deliberately omitted: it only unlocks a handful of jax tests but
  # drags in `tensorflow-bin`/`tf2onnx`, which fail to evaluate on Python 3.14 and on Darwin.
  # Most of them are guarded upstream by `TFP_INSTALLED`, the rest are listed in `disabledTests`.
  nativeCheckInputs = [
    jax
    jaxlib
    numba
    pytest-benchmark
    pytest-mock
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  pytestFlags = [ "--benchmark-disable" ];

  pythonImportsCheck = [ "pytensor" ];

  # Ensure that the installed package is used instead of the source files from the current workdir
  preCheck = ''
    rm -rf pytensor
  '';

  disabledTests = [
    # AssertionError: Not equal to tolerance rtol=0.0001, atol=0
    "test_Searchsorted"

    # `det` of a singular matrix: jax returns -1.3e-116 where numpy returns 0.0
    "test_jax_basic"

    # NotImplementedError: No JAX implementation for Op {betaincinv,gammainccinv,gammaincinv}.
    # These need `tensorflow-probability` but, unlike the other tfp tests, are not guarded
    # upstream by `TFP_INSTALLED`.
    "test_betaincinv"
    "test_gammainccinv"
    "test_gammaincinv"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    # These hardcode `getrefcount(x) == 3`, but CPython 3.14 passes locals to calls as borrowed
    # references, so the count is one lower.
    "test_sparse_creation_refcount"
    "test_sparse_passthrough_refcount"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Numerical assertion error
    # tests.unittest_tools.WrongValue: WrongValue
    "test_op_sd"
    "test_op_ss"

    # AssertionError: equal_computations failed
    "test_infer_shape_db_handles_xtensor_lowering"

    # With fastmath=False, the LLVM IR still contains a `fcmp reassoc` instruction
    # AssertionError: assert True == False
    "test_config_options_fastmath_vectorized"

    # pytensor.link.c.exceptions.CompileError: Compilation failed (return status=1)
    "OpFromGraph"
    "add"
    "cls_ofg1"
    "direct"
    "multiply"
    "test_AddDS"
    "test_AddSD"
    "test_AddSS"
    "test_MulDS"
    "test_MulSD"
    "test_MulSS"
    "test_NoOutputFromInplace"
    "test_OpFromGraph"
    "test_adv_sub1_sparse_grad"
    "test_alloc"
    "test_binary"
    "test_borrow_input"
    "test_borrow_output"
    "test_cache_race_condition"
    "test_check_for_aliased_inputs"
    "test_clinker_literal_cache"
    "test_csm_grad"
    "test_csm_unsorted"
    "test_csr_dense_grad"
    "test_debugprint"
    "test_ellipsis_einsum"
    "test_empty_elemwise"
    "test_flatten"
    "test_fprop"
    "test_get_item_list_grad"
    "test_grad"
    "test_infer_shape"
    "test_jax_pad"
    "test_kron"
    "test_masked_input"
    "test_max"
    "test_modes"
    "test_mul_s_v_grad"
    "test_multiple_outputs"
    "test_nnet"
    "test_not_inplace"
    "test_numba_Cholesky_grad"
    "test_numba_pad"
    "test_optimizations_preserved"
    "test_overided_function"
    "test_potential_output_aliasing_induced_by_updates"
    "test_profiling"
    "test_rebuild_strict"
    "test_runtime_broadcast_c"
    "test_scan_err1"
    "test_scan_err2"
    "test_shared"
    "test_size_implied_by_broadcasted_parameters"
    "test_solve_triangular_grad"
    "test_structured_add_s_v_grad"
    "test_structureddot_csc_grad"
    "test_structureddot_csr_grad"
    "test_sum"
    "test_swap_SharedVariable_with_given"
    "test_test_value_op"
    "test_unary"
    "test_unbroadcast"
    "test_update_equiv"
    "test_update_same"
  ];

  disabledTestPaths = [
    # Don't run the most compute-intense tests
    "tests/scan/"
    "tests/tensor/"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "rel-(.+)"
    ];
  };

  meta = {
    description = "Python library to define, optimize, and efficiently evaluate mathematical expressions involving multi-dimensional arrays";
    mainProgram = "pytensor-cache";
    homepage = "https://github.com/pymc-devs/pytensor";
    changelog = "https://github.com/pymc-devs/pytensor/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      bcdarwin
    ];
  };
})
