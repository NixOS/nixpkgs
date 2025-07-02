{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  scikit-build-core,
  setuptools-scm,

  # nativeBuildInputs
  cmake,
  gfortran,
  ninja,

  # buildInputs
  blas,
  lapack,

  # dependencies
  numpy,

  # tests
  pytestCheckHook,
  pytest-timeout,
  scipy,
}:

buildPythonPackage (finalAttrs: {
  pname = "slycot";
  version = "0.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "python-control";
    repo = "slycot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PAG7K4RF5fE+dF9WspvIxNXxJYW3KtKjSQlo/VNIJX0=";
    fetchSubmodules = true;
  };

  build-system = [
    scikit-build-core
    setuptools-scm
  ];
  dontUseCmakeConfigure = true;

  nativeBuildInputs = [
    cmake
    gfortran
    ninja
  ];

  buildInputs = [
    blas
    lapack
  ];

  dependencies = [
    numpy
  ];

  nativeCheckInputs = [
    pytest-timeout
    pytestCheckHook
    scipy
  ];

  preCheck = ''
    rm -rf slycot
  '';

  pytestFlags = [
    "--pyargs"
    "slycot"
  ];

  pythonImportsCheck = [ "slycot" ];

  meta = {
    description = "Python wrapper for included SLICOT Fortran library";
    changelog = "https://github.com/python-control/slycot/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/python-control/slycot";
    license = with lib.licenses; [
      gpl2Only # slycot wrapper
      bsd3 # Fortran SLICOT library
      gpl3Plus # GPL-3.0 for the GCC-exception runtime parts
      bsd2 # BSD-2-Clause for specific build utilities
    ];
    maintainers = with lib.maintainers; [ Peter3579 ];
  };
})
