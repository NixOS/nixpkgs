{
  lib,
  config,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  cudaPackages,
  cython,
  setuptools,

  # dependencies
  cuda-bindings,
  cuda-core,
  cuda-pathfinder,
  numpy,

  cudaSupport ? config.cudaSupport,
}:

buildPythonPackage.override { stdenv = cudaPackages.backendStdenv; } (finalAttrs: {
  pname = "nvmath-python";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "nvmath-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hCbOJNAabQJoaqKryvqjXLFLUgAT2We3fdZ5dC4mYak=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"cuda-toolkit[cudart,nvcc] >=13.1,<14",' ""
  '';

  preConfigure = ''
    export BUILD_NPROC="$NIX_BUILD_CORES"
  '';

  build-system = [
    cython
    setuptools
  ];

  dependencies = [
    cuda-bindings
    cuda-core
    cuda-pathfinder
    numpy
  ];

  nativeBuildInputs = [
    cudaPackages.cuda_nvcc
  ];

  buildInputs = [
    cudaPackages.cuda_cudart
  ];

  pythonImportsCheck = [
    "nvmath"
  ];

  meta = {
    description = "NVIDIA Math Libraries for the Python Ecosystem";
    homepage = "https://pypi.org/project/nvmath-python";
    changelog = "https://docs.nvidia.com/cuda/nvmath-python/${finalAttrs.version}/release-notes.html";
    license = with lib.licenses; [ asl20 ];
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [
      cuda
      ngi
    ];
    broken = !cudaSupport || cudaPackages.cudaOlder "13.1" || cudaPackages.cudaAtLeast "14";
  };
})
