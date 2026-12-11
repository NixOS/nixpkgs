{
  lib,
  config,
  buildPythonPackage,
  cudaPackages,
  fetchFromGitHub,
  replaceVars,
  pythonOlder,

  # build-system
  cuda-bindings,
  cuda-pathfinder,
  cython,
  setuptools,
  setuptools-scm,

  # dependencies
  numpy,

  # tests
  cffi,
  cloudpickle,
  docutils,
  packaging,
  psutil,
  pyglet,
  pytestCheckHook,

  # passthru
  cuda-core,
  python,
  runCommand,

  cudaSupport ? config.cudaSupport,
}:
buildPythonPackage.override { stdenv = cudaPackages.backendStdenv; } (finalAttrs: {
  pname = "cuda-core";
  version = "1.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "cuda-python";
    tag = "cuda-core-v${finalAttrs.version}";
    # The build requires the pinned CCCL submodule (cuda_core/third_party/cccl)
    fetchSubmodules = true;
    hash = "sha256-6flY8rPwBH+t9KuCkQsulfXDX1ZPY/kxe1uxN0IjbQ0=";
  };

  sourceRoot = "${finalAttrs.src.name}/cuda_core";

  env = {
    # The build reads the CUDA major version from $CUDA_HOME/include/cuda.h and adds $CUDA_HOME/include to the include
    # path; every other header comes from buildInputs.
    CUDA_HOME = lib.getInclude cudaPackages.cuda_cudart;
    # fetchgit (needed for fetchSubmodules) does not expand .git_archival.txt
    SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;
    # clang-tidy only lints the handwritten C++ sources
    CUDA_PYTHON_SKIP_CLANG_TIDY = "1";
  };

  patches =
    # Tests compile code with NVRTC against $CUDA_HOME/include and its cccl/ subdirectory, which assumes one CUDA Toolkit
    # root. Point them at the separate CCCL and runtime header prefixes instead. Only when testing, so that the package
    # itself doesn't depend on CCCL.
    lib.optionals finalAttrs.doInstallCheck [
      (replaceVars ./cuda-include-paths.patch {
        cccl = "${lib.getInclude cudaPackages.cccl}/include";
        cudartInclude = "${lib.getInclude cudaPackages.cuda_cudart}/include";
      })
    ];

  postPatch =
    # Relax cython constraint: https://github.com/NVIDIA/cuda-python/pull/2771
    ''
      substituteInPlace pyproject.toml \
        --replace-fail \
          '"Cython>=3.2.5,<3.3",' \
          '"Cython>=3.2.5",'
    ''
    # clang-tidy is only used for linting, which we skip (see CUDA_PYTHON_SKIP_CLANG_TIDY)
    + ''
      sed -i '/"clang-tidy==/d' pyproject.toml
    ''
    # Cython 3.3 warns that some attribute accesses are not usefully protected by critical_section
    # (only relevant for free-threaded builds), which fails the build with python 3.13.
    # Fixed by the same upstream PR.
    + lib.optionalString (pythonOlder "3.14") ''
      substituteInPlace build_hooks.py \
        --replace-fail \
          "_CythonOptions.warning_errors = True" \
          "_CythonOptions.warning_errors = False"
    '';

  build-system = [
    cuda-bindings
    cuda-pathfinder
    cython
    setuptools
    setuptools-scm
  ];

  nativeBuildInputs = [
    cudaPackages.cuda_nvcc
  ];

  buildInputs = [
    cudaPackages.cuda_crt # crt/host_defines.h, included by cuda_runtime_api.h via the vendored CCCL
    cudaPackages.cuda_nvrtc # nvrtc.h
    cudaPackages.cuda_profiler_api # cudaProfiler.h
  ]
  # The RDC test fixtures compile tests/test_binaries/saxpy.cu with nvcc
  ++ lib.optionals finalAttrs.doInstallCheck [
    cudaPackages.cuda_cudart # cuda_runtime.h
  ];

  preBuild = ''
    export CUDA_PYTHON_PARALLEL_LEVEL=$NIX_BUILD_CORES
  '';

  dependencies = [
    cuda-bindings
    cuda-pathfinder
    numpy
  ];

  pythonImportsCheck = [ "cuda.core" ];

  preCheck =
    # Force tests to import `cuda.core` from `$out` instead of from `$PWD`
    ''
      rm -rf cuda/core
    ''
    # The checkpoint scenarios run in a child interpreter started with -I, which ignores PYTHONPATH and so can't import
    # pytest
    + ''
      substituteInPlace tests/test_checkpoint.py \
        --replace-fail \
          '[sys.executable, "-I", ' \
          '[sys.executable, '
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    ''
    # Samples run from their own directory, outside of sourceRoot (hence read-only), and write their outputs there
    + ''
      chmod -R u+w ../samples
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    '';

  nativeCheckInputs = [
    cffi
    cloudpickle
    docutils
    packaging
    psutil
    pyglet
    pytestCheckHook
    setuptools
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  # Don't collect the tests of the vendored CCCL submodule (third_party/cccl)
  enabledTestPaths = [ "tests" ];

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # Don't collect the tests of the vendored CCCL submodule (third_party/cccl)
  enabledTestPaths = [ "tests" ];

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  disabledTests = [
    # Fail inside the sandbox:
    #   cuda.bindings.nvml.UnknownError: Unknown Error
    #   hwloc/linux: failed to find sysfs cpu topology directory, aborting linux discovery.
    "test_affinity"
    "test_device_cpu_affinity"
    "test_device_pci_bus_id"
    "test_device_pci_info"
    "test_system_event_device_resolves_pci_bus_id"
    "test_to_cuda_device"
    "test_to_system_device"

    # cuda.core._utils.cuda_utils.CUDAError: CUDA_ERROR_INVALID_VALUE
    "test_host_numa_current_location_hint"

    # cuda-bindings 13.4 has enum members this release of cuda.core doesn't map yet (BRAND_NVIDIA_NPU,
    # NvlinkVersion.VERSION_6_0, EVENT_REASON_BOARD_LIMIT, ...), and recent drivers report them:
    #   ValueError: Unknown clock event reason bit: 1024
    "test_wrapper_covers_all_binding_members"
    "test_clock_event_reasons"

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Inspect the sources, which are removed in preCheck:
    #   FileNotFoundError: [Errno 2] No such file or directory: '/build/source/cuda_core/cuda/core/...'
    "test_missing_table_entry_names_the_mismatch"
    "test_null_baseline_entry_fails_the_fill_once_and_latches"

    # Spawns an interpreter without PYTHONPATH: ModuleNotFoundError: No module named 'cuda'
    "test_keyboard_interrupt_during_a_fill_reaches_the_user"

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Assumes green context SM partitions of at least 8 on compute capability >= 9.0; GB10 (12.1) reports 2
    "test_arch_constraints_hopper_plus"
  ];

  disabledTestPaths = [
    # AssertionError (tries to run an external python process that imports `cuda`)
    # ModuleNotFoundError: No module named 'cuda'
    "tests/test_rlcompleter_patch.py"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    # Check the consistency of the source tree, which is removed in preCheck, and spawn interpreters without
    # PYTHONPATH (ModuleNotFoundError: No module named 'cuda')
    "tests/test_bindings_floor.py"
    "tests/test_rt_layout.py"

    # Tests the build backend, which we don't need here
    # ModuleNotFoundError: No module named 'distutils'
    "tests/test_build_hooks.py"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  # Tests require a GPU
  doCheck = false;

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
    tests = {
      import-clean-env =
        runCommand "import-clean-env-cuda-core"
          {
            nativeBuildInputs = [ (python.withPackages (_: [ finalAttrs.finalPackage ])) ];
          }
          ''
            python -c 'import cuda.core'
            touch $out
          '';
    };
    gpuCheck = cuda-core.overridePythonAttrs {
      requiredSystemFeatures = [ "cuda" ];
      doCheck = true;
    };
  };

  meta = {
    description = "Pythonic interface to the CUDA runtime";
    homepage = "https://nvidia.github.io/cuda-python/cuda-core/latest";
    downloadPage = "https://github.com/NVIDIA/cuda-python/tree/main/cuda_core";
    changelog = "https://nvidia.github.io/cuda-python/cuda-core/latest/release/${finalAttrs.version}-notes.html";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
    ];
    teams = [ lib.teams.cuda ];
    broken = !cudaSupport;
  };
})
