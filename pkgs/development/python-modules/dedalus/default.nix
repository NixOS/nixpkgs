{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  stdenv,

  # Non-python deps
  mpi,
  fftwMpi,
  llvmPackages,

  # Build-time deps
  cython,
  setuptools,

  # Runtime deps
  docopt,
  h5py,
  matplotlib,
  numexpr,
  scipy,
  xarray,

  # Build- & runtime deps
  mpi4py,
  numpy,

  # Test-runner deps
  pytestCheckHook,
  pytest-xdist,
}:

buildPythonPackage (finalAttrs: {
  pname = "dedalus";
  version = "3.0.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "DedalusProject";
    repo = "dedalus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/XooCYiA2NdPS9Djzwe4SymPnZNNpfYoGHKxd68kSmc=";
  };

  env = {
    FFTW_PATH = "${lib.getDev fftwMpi}";
    MPI_PATH = "${lib.getDev mpi}";
  };

  preBuild = ''
    export CC="${lib.getDev mpi}/bin/mpicc";
  '';

  buildInputs = [
    mpi
    fftwMpi
  ]
  ++ lib.optionals stdenv.cc.isClang [ llvmPackages.openmp ];

  build-system = [
    cython
    mpi4py
    numpy
    setuptools
  ];

  dependencies = [
    docopt
    # NOTE: Supposed to use h5py with parallel HDF5 (MPI), but nixpkgs' h5py uses serial HDF (no MPI), so distributed/multi-process file output may not work.
    h5py
    matplotlib
    mpi4py
    numexpr
    numpy
    scipy
    xarray
  ];

  pythonRemoveDeps = [
    "py"
    "pytest"
    "pytest-benchmark"
    "pytest-cov"
    "pytest-xdist"
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-xdist
  ];

  # https://github.com/NixOS/nixpkgs/issues/255262
  # detecting source dir as a python package confuses pytest
  preCheck = ''
    rm dedalus/__init__.py
  '';

  enabledTestPaths = [ "dedalus/tests" ];

  disabledTests = [
    # https://github.com/DedalusProject/dedalus/blob/ca3efc14e17c4e6f602d7408f34186e043d82cb3/dedalus/tests/__init__.py#L14
    "test_spherical_ncc.py"
    "test_cylinder_ncc.py"
  ];

  pythonImportsCheck = [ "dedalus" ];

  meta = {
    description = "Flexible framework for solving PDEs with modern spectral methods";
    longDescription = ''
      Dedalus is a flexible framework for solving partial differential equations using modern spectral methods.
      The code is open-source and developed by a team of researchers studying astrophysical, geophysical, and biological fluid dynamics.
    '';
    homepage = "https://dedalus-project.org/";
    changelog = "https://github.com/DedalusProject/dedalus/releases/tag/${finalAttrs.src.tag}";
    downloadPage = "https://github.com/DedalusProject/dedalus";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ charps ];
  };
})
