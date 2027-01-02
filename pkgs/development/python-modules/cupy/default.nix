{
  lib,
  buildPythonPackage,
  cudaPackages,
  fetchFromGitHub,

  # build-system
  cython_3_2,
  packaging,
  setuptools,

  # nativeBuildInputs
  autoAddDriverRunpath,
  writableTmpDirAsHomeHook,

  # dependencies
  cuda-bindings,
  cuda-core,
  cuda-pathfinder,
  numpy,
  nvmath-python,
}:
let
  useCudaPython = cudaPackages.cudaAtLeast "13.5" && !nvmath-python.meta.broken;
  cudaLibraries = lib.mapAttrs (name: pkg: "${lib.getLib pkg}/lib/lib${name}.so") (
    with cudaPackages;
    {
      cublas = libcublas;
      cusolver = libcusolver;
      cusparse = libcusparse;
      curand = libcurand;
      inherit nccl;
      cutensor = libcutensor;
      cutensorMg = libcutensor;
      cusparseLt = libcusparse_lt;
    }
  );
in
buildPythonPackage.override { stdenv = cudaPackages.backendStdenv; } (finalAttrs: {
  pname = "cupy";
  version = "14.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cupy";
    repo = "cupy";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-ZzxP9XeThiiuJLuM7/TluKCig8l2Ofcfib5CqpX3Z6o=";
  };

  patches = [
    # Let cupy_setup_build.py find static libraries (.a) from buildInputs.
    # By default, it looks for them in `$CUDA_PATH/lib{64,}`.
    ./link-static-libraries.patch
  ];

  postPatch =
    # Inject absolute path to nvcc instead of relying on runtime discovery heuristics
    ''
      substituteInPlace cupy/_environment.py \
        --replace-fail \
          "nvcc_path = os.environ.get('NVCC', None)" \
          "return '${lib.getExe cudaPackages.cuda_nvcc}'"
    ''
    # Inject absolute path to CUDA libraries which get disovered at runtime
    + ''
      substituteInPlace cupy/_core/core.pyx cupy/cuda/jitify.pyx cupy/fft/_callback.pyx \
        --replace-fail \
          "find_nvidia_header_directory('cudart')" \
          "'${lib.getInclude cudaPackages.cuda_cudart}/include'"

      substituteInPlace cupy/cuda/__init__.py \
        --replace-fail \
          "from cuda import pathfinder" \
          "from ctypes import CDLL" \
        --replace-fail \
          'pathfinder.load_nvidia_dynamic_lib("nvrtc")' \
          'CDLL("${lib.getLib cudaPackages.cuda_nvrtc}/lib/libnvrtc.so")' \
        --replace-fail \
          "except pathfinder.DynamicLibNotFoundError as e:" \
          "except OSError as e:" \
        --replace-fail \
          'pathfinder.load_nvidia_dynamic_lib("cufft")' \
          'CDLL("${lib.getLib cudaPackages.libcufft}/lib/libcufft.so")'

      substituteInPlace cupy_backends/cuda/libs/__init__.py \
        --replace-fail \
          "from cuda import pathfinder as _pathfinder" \
          "from ctypes import CDLL as _CDLL" \
        --replace-fail \
          "_pathfinder.load_nvidia_dynamic_lib(pathfinder_name)" \
          'if pathfinder_name in ("cusparse", "cusolver"):
                          _CDLL("${lib.getLib cudaPackages.libnvjitlink}/lib/libnvJitLink.so")
                      _CDLL(${builtins.toJSON cudaLibraries}[pathfinder_name])' \
        --replace-fail \
          "except _pathfinder.DynamicLibNotFoundError as e:" \
          "except OSError as e:"

      substituteInPlace cupy/fft/_fft_nvmath.py \
        --replace-fail \
          "from nvmath.bindings import cufft as nvmath_cufft" \
          'from ctypes import CDLL
      CDLL("${lib.getLib cudaPackages.libcufft}/lib/libcufft.so")
      from nvmath.bindings import cufft as nvmath_cufft'

      substituteInPlace cupy/cuda/cufft.pyx \
        --replace-fail \
          "from cuda import pathfinder" \
          "from ctypes import CDLL" \
        --replace-fail \
          "loaded_dl = pathfinder.load_nvidia_dynamic_lib('cufft')" \
          "loaded_dl = CDLL('${lib.getLib cudaPackages.libcufft}/lib/libcufft.so')" \
        --replace-fail \
          "handle = loaded_dl._handle_uint" \
          "handle = loaded_dl._handle"

      substituteInPlace cupy_backends/cuda/api/_runtime_softlink.pxi \
        --replace-fail \
          "from cuda import pathfinder" \
          "from ctypes import CDLL" \
        --replace-fail \
          "loaded_dl = pathfinder.load_nvidia_dynamic_lib('cudart')" \
          "loaded_dl = CDLL('${lib.getLib cudaPackages.cuda_cudart}/lib/libcudart.so')" \
        --replace-fail \
          "handle = loaded_dl._handle_uint" \
          "handle = loaded_dl._handle"

      substituteInPlace cupy_backends/cuda/libs/{_cnvrtc.pxi,cusolver.pyx,cusparse.pyx} \
        --replace-fail "from cuda import pathfinder" "from ctypes import CDLL" \
        --replace-fail "loaded_dl._handle_uint" "loaded_dl._handle"
      substituteInPlace cupy_backends/cuda/libs/_cnvrtc.pxi \
        --replace-fail "pathfinder.load_nvidia_dynamic_lib('nvrtc')" "CDLL('${lib.getLib cudaPackages.cuda_nvrtc}/lib/libnvrtc.so')"
      substituteInPlace cupy_backends/cuda/libs/cusolver.pyx \
        --replace-fail "pathfinder.load_nvidia_dynamic_lib('cusolver')" "CDLL('${cudaLibraries.cusolver}')"
      substituteInPlace cupy_backends/cuda/libs/cusparse.pyx \
        --replace-fail "pathfinder.load_nvidia_dynamic_lib('cusparse')" "CDLL('${cudaLibraries.cusparse}')"

      substituteInPlace cupy/cuda/compiler.py \
        --replace-fail \
          "cudadevrt = get_cuda_path()" \
          "return '${lib.getOutput "static" cudaPackages.cuda_cudart}/lib/libcudadevrt.a'"
    '';

  env = {
    CUPY_USE_CUDA_PYTHON = if useCudaPython then "1" else "0";
    CUPY_INCLUDE_PATH = "${lib.getInclude cudaPackages.cuda_cudart}/include";
    LDFLAGS = toString [
      # Fake libcuda.so (the real one is deployed impurely)
      "-L${lib.getOutput "stubs" cudaPackages.cuda_cudart}/lib/stubs"
    ];
  };

  # See https://docs.cupy.dev/en/v10.2.0/reference/environment.html. Setting both
  # CUPY_NUM_BUILD_JOBS and CUPY_NUM_NVCC_THREADS to NIX_BUILD_CORES results in
  # a small amount of thrashing but it turns out there are a large number of
  # very short builds and a few extremely long ones, so setting both ends up
  # working nicely in practice.
  preConfigure = ''
    export CUPY_NUM_BUILD_JOBS="$NIX_BUILD_CORES"
    export CUPY_NUM_NVCC_THREADS="$NIX_BUILD_CORES"
  '';

  enableParallelBuilding = true;

  build-system = [
    cython_3_2
    packaging
    setuptools
  ];

  nativeBuildInputs = [
    autoAddDriverRunpath
    cudaPackages.cuda_nvcc

    writableTmpDirAsHomeHook # Needed for pythonImportsCheck
  ];

  buildInputs = with cudaPackages; [
    cuda_cudart # cuda.h, cuda_runtime.h, libcudart_static.a
    cuda_cuxxfilt # nv_decode.h
    cuda_nvrtc # nvrtc.h
    nvtx # nvToolsExt.h
    cuda_profiler_api # cuda_profiler_api.h
    libcublas # cublas_v2.h
    libcufft # cufft.h
    libcurand # curand.h
    libcusolver # cusolverDn.h
    libcusparse # cusparse.h
    libcusparse_lt # cusparseLt.h
    libcutensor # cutensor.h
    nccl # nccl.h

    (lib.getOutput "static" cuda_cuxxfilt) # libcufilt.a
  ];

  dependencies = [
    cuda-pathfinder
    numpy
  ]
  ++ lib.optionals useCudaPython [
    cuda-bindings
    cuda-core
    nvmath-python
  ];

  pythonImportsCheck = [
    "cupy"
    "cupy_backends"
    "cupyx"
  ];

  # Won't work with the GPU, whose drivers won't be accessible from the build sandbox
  doCheck = false;

  meta = {
    description = "NumPy-compatible matrix library accelerated by CUDA";
    homepage = "https://cupy.dev/";
    changelog = "https://github.com/cupy/cupy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [ GaetanLepage ];
    teams = [ lib.teams.cuda ];
  };
})
