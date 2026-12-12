{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # Non-python deps
  openmpi,
  fftw,

  # Build-time deps
  cython,
  setuptools,
  wheel,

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
  pytest,
  pytest-benchmark,
  pytest-cov,
  pytest-xdist,
}:

let
  fftw' = fftw.override { enableMpi = true; };
in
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
    FFTW_PATH = "${lib.getDev fftw'}";
    MPI_PATH = "${lib.getDev openmpi}";
    CC = "${openmpi}/bin/mpicc";
    OMP_NUM_THREADS = 1;
    NUMEXPR_MAX_THREADS = 1;
  };

  buildInputs = [
    openmpi
    fftw'
  ];

  build-system = [
    cython
    mpi4py
    numpy
    setuptools
    wheel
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

  doCheck = true;

  pythonRemoveDeps = [
    "py"
    "pytest"
    "pytest-benchmark"
    "pytest-cov"
    "pytest-xdist"
  ];

  nativeCheckInputs = [
    pytest
    pytest-benchmark
    pytest-cov
    pytest-xdist
  ];

  checkPhase = ''
    runHook preCheck
    mkdir -p "$TMPDIR/dedalus-tests" && cd "$TMPDIR/dedalus-tests"
    python -m dedalus test
    runHook postCheck
  '';

  pythonImportsCheck = [ "dedalus" ];

  meta = {
    description = "A flexible framework for solving PDEs with modern spectral methods";
    longDescription = "Dedalus is a flexible framework for solving partial differential equations using modern spectral methods. The code is open-source and developed by a team of researchers studying astrophysical, geophysical, and biological fluid dynamics.";
    homepage = "https://dedalus-project.github.io/";
    changelog = "https://github.com/DedalusProject/dedalus/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://github.com/DedalusProject/dedalus";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ charps ];
  };
})
