{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  setuptools-scm,

  # nativeBuildInputs
  cmake,
  ninja,

  # dependencies
  cloudpickle,
  numpy,
  torch,

  # tests
  h5py,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "tensordict";
  version = "0.17.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytorch";
    repo = "tensordict";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4OFPdxiFhmissu3pk/HjfJ9DQO618i3+P+0FYH3OKtg=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  nativeBuildInputs = [
    cmake
    ninja
  ];
  dontUseCmakeConfigure = true;

  dependencies = [
    cloudpickle
    numpy
    torch
  ];

  pythonImportsCheck = [ "tensordict" ];

  # Prevent the source files from being imported at test time
  preCheck = ''
    rm -f tensordict/__init__.py
  '';

  nativeCheckInputs = [
    h5py
    pytestCheckHook
  ];

  disabledTestPaths =
    lib.optionals stdenv.hostPlatform.isDarwin [
      # Hangs forever
      "test/distributed/test_distributed.py"

      # Requires loopback networking unavailable in the sandbox
      "test/tensordict/test_packed.py::TestUnsupported::test_raises["
    ]
    ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
      # RuntimeError: Failed to initialize cpuinfo!
      "test/tensordict/test_packed.py::TestStates::test_device"
    ];

  disabledTests = [
    # Tests upstream's CI installer script (.github/scripts/install_ci_tool.sh), irrelevant here
    "test_ci_installer_checks_before_execution"

    # TypeError: not all arguments converted during string formatting
    "test_dtensor"

    # hangs forever on some CPUs
    "test_map_iter_interrupt_early"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # RuntimeError: Failed to initialize cpuinfo!
    "test_apply_keeps_lock[half"
    "test_apply_locked_reads[half"
    "test_apply_none_buffer[half"
    "test_apply_none_buffer_and_nested_other[half"
    "test_apply_none_buffer_and_other[half"
    "test_apply_none_parameter[half"
    "test_cast_filter_class_default"
    "test_cast_filter_inheritance"
    "test_cast_to"
    "test_casts"
    "test_dtype_shorthand_cast_filter"
    "test_half_precision[torch.float16]"
    "test_has_typed_tensordict_lazy_stack_stacks"
    "test_load_state_dict_not_a_leaf_order["
    "test_method[float16-batch]"
    "test_method[half-batch]"
    "test_per_row_in_half_precision[torch.float16]"
    "test_td_params_cast"
    "test_to_dtype_cast_filter"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Hangs due to the use of a pool
    "test_chunksize_num_chunks"
    "test_index_with_generator"
    "test_map_exception"
    "test_map"
    "test_multiprocessing"

    # test_packed.py segfaults because MPS does not support pin_memory
    # https://github.com/pytorch/pytorch/issues/86060
    "test_method[pin_memory-"
  ];

  meta = {
    description = "Pytorch dedicated tensor container";
    changelog = "https://github.com/pytorch/tensordict/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/pytorch/tensordict";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
