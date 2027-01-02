{
  lib,
  fetchFromGitHub,
  stdenv,

  cmake,
  crocoddyl,
  ctestCheckHook,
  jrl-cmakemodules,
  llvmPackages,
  proxsuite,
  nix-update-script,

  withDoc ? stdenv.hostPlatform == stdenv.buildPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mim-solvers";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "machines-in-motion";
    repo = "mim_solvers";
    tag = "v${finalAttrs.version}";
    hash = "sha256-t21zzUo+Oiqvr3lYN9v1lCeoki3I1FWPqo3gWzM6Kdw=";
  };

  outputs = [
    "out"
  ]
  ++ lib.optional withDoc "doc";

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsNativeBuildInputs;

  buildInputs = [
    jrl-cmakemodules
  ]
  ++ lib.optional (stdenv.hostPlatform.isDarwin && crocoddyl.withMultithread) llvmPackages.openmp;

  propagatedBuildInputs = [
    crocoddyl
    proxsuite
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_PYTHON_INTERFACE" false)
    (lib.cmakeBool "BUILD_WITH_PROXSUITE" true)
    (lib.cmakeBool "BUILD_WITH_MULTITHREADS" crocoddyl.withMultithread)
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsCmakeFlags;

  nativeCheckInputs = [
    ctestCheckHook
  ];
  disabledTests = [
    # Fails with osqp>=1.0.0
    # See https://github.com/machines-in-motion/mim_solvers/pull/67
    "py-test-clqr-osqp"
    # need removed ActuationModelMultiCopterBase in crocoddyl 3.1.0
    "py-test-sqp-no-reg"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Several errors such as:
    # /build/source/tests/test_solvers.cpp(296):
    # error: in "test_SolverCSQP__PointMass1D_X-Ineq-All_U-Eq-All/boost__bind(&test_solver_convergence_ solver_type_ problem_type_ model_type_ x_cstr_type_ u_cstr_type)":
    # check solver_cast->get_norm_dual() <= solver_cast->get_norm_dual_tolerance() has failed
    # Reported upstream: https://github.com/machines-in-motion/mim_solvers/issues/69
    "test_solvers"
  ];
  doCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Numerical solvers used in the Machines in Motion Laboratory";
    homepage = "https://github.com/machines-in-motion/mim_solvers";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ nim65s ];
    platforms = lib.platforms.all;
  };
})
