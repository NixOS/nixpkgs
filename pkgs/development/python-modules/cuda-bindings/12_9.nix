{
  replaceVars,
  cudaLibPaths,
}:
{
  version = "12.9.11";
  # The CUDA 12 bindings moved to their own source root in 12.9.11
  # https://github.com/NVIDIA/cuda-python/pull/3172
  sourceDir = "cuda_bindings_12";
  sourceHash = "sha256-2ITFNF/DqrXORH9wVzlBQZIelqebPniR2uqW2RnSMRQ=";

  nvidiaLibsPatch = replaceVars ./patch-nvidia-libs-paths_12_9.patch {
    inherit (cudaLibPaths)
      libcuda
      libcudart
      libcufile
      libnvfatbin
      libnvjitlink
      libnvml
      libnvrtc
      libnvvm
      ;
  };

  pythonImportsCheck = [
    "cuda.bindings.nvfatbin"
    "cuda.bindings.nvml"
  ];

  disabledTestPaths = [
    # Tests the build backend from the source tree, which preCheck removes, causing:
    #   FileNotFoundError: [Errno 2] No such file or directory: '.../cuda/bindings/cydriver.pxd'
    "tests/test_build_hooks.py"
  ];

  disabledTests = [
    # sysfs cpu topology is not available in the sandbox, causing:
    #   cuda.bindings.nvml.UnknownError: Unknown Error
    #   hwloc/linux: failed to find sysfs cpu topology directory, aborting linux discovery.
    "test_device_get_cpu_affinity_within_scope"
    "test_device_get_memory_affinity"

    # Requires the nvidia_fs kernel module (GPUDirect Storage), causing:
    #   cuda.bindings.cufile.cuFileError: NVFS_SETUP_ERROR (5033): NVFS driver initialization error
    "test_buf_register_already_registered"
    "test_buf_register_host_memory"
    "test_buf_register_invalid_flags"
    "test_buf_register_large_buffer"
    "test_buf_register_multiple_buffers"
    "test_buf_register_simple"
    "test_driver_open"
  ];
}
