{
  lib,
  stdenv,
  config,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  setuptools-scm,

  # dependencies
  blas,
  lapack,

  # env
  suitesparse,

  # tests
  unittestCheckHook,

  glpk ? null,
  gsl ? null,
  fftw ? null,
  withGlpk ? true,
  withGsl ? true,
  withFftw ? true,
  cudaSupport ? config.cudaSupport,
  cudaPackages,
}:

assert (!blas.isILP64) && (!lapack.isILP64);
let
  effectiveStdenv = if cudaSupport then cudaPackages.backendStdenv else stdenv;
in

buildPythonPackage.override { stdenv = effectiveStdenv; } (finalAttrs: {
  pname = "cvxopt";
  version = "1.3.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cvxopt";
    repo = "cvxopt";
    tag = finalAttrs.version;
    hash = "sha256-DVyveUNn4ID7RXHwnfvfGu+25vHu7bLQQHHXN2NrVDw=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  buildInputs = [
    blas
    lapack
  ]
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_cudart # driver_types.h
    cudaPackages.libcublas # cublas_v2.h
  ];

  # similar to Gsl, glpk, fftw there is also a dsdp interface
  # but dsdp is not yet packaged in nixpkgs
  env = {
    CVXOPT_BLAS_LIB = "blas";
    CVXOPT_LAPACK_LIB = "lapack";
    CVXOPT_BUILD_DSDP = "0";
    CVXOPT_SUITESPARSE_LIB_DIR = "${lib.getLib suitesparse}/lib";
    CVXOPT_SUITESPARSE_INC_DIR = "${lib.getDev suitesparse}/include";
  }
  // lib.optionalAttrs withGsl {
    CVXOPT_BUILD_GSL = "1";
    CVXOPT_GSL_LIB_DIR = "${lib.getLib gsl}/lib";
    CVXOPT_GSL_INC_DIR = "${lib.getDev gsl}/include";
  }
  // lib.optionalAttrs withGlpk {
    CVXOPT_BUILD_GLPK = "1";
    CVXOPT_GLPK_LIB_DIR = "${lib.getLib glpk}/lib";
    CVXOPT_GLPK_INC_DIR = "${lib.getDev glpk}/include";
  }
  // lib.optionalAttrs withFftw {
    CVXOPT_BUILD_FFTW = "1";
    CVXOPT_FFTW_LIB_DIR = "${lib.getLib fftw}/lib";
    CVXOPT_FFTW_INC_DIR = "${lib.getDev fftw}/include";
  }
  // lib.optionalAttrs effectiveStdenv.hostPlatform.isDarwin {
    # clang 23 makes -Wincompatible-pointer-types an error
    # src/C/umfpack.c passes Py_ssize_t* (long*) where UMFPACK wants int64_t* (long long*)
    NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";
  };

  nativeCheckInputs = [ unittestCheckHook ];

  unittestFlags = [
    "--start-directory=tests"
  ];

  pythonImportsCheck = [ "cvxopt" ];

  meta = {
    description = "Python Software for Convex Optimization";
    homepage = "https://cvxopt.org/";
    changelog = "https://github.com/cvxopt/cvxopt/releases/tag/${finalAttrs.src.tag}";
    longDescription = ''
      CVXOPT is a free software package for convex optimization based on the
      Python programming language. It can be used with the interactive
      Python interpreter, on the command line by executing Python scripts,
      or integrated in other software via Python extension modules. Its main
      purpose is to make the development of software for convex optimization
      applications straightforward by building on Python's extensive
      standard library and on the strengths of Python as a high-level
      programming language.
    '';
    maintainers = with lib.maintainers; [ edwtjo ];
    license = lib.licenses.gpl3Plus;
  };
})
