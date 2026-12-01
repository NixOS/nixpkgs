{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  setuptools,

  # dependencies
  absl-py,
  distutils,
  h5py,
  ml-dtypes,
  namex,
  numpy,
  onnxruntime,
  optree,
  orbax-checkpoint,
  packaging,
  pythonAtLeast,
  rich,
  scikit-learn,
  tensorflow,
  tf2onnx,

  # tests
  dm-tree,
  jax,
  pandas,
  pydot,
  pytestCheckHook,
  tf-keras,
  torch,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "keras";
  version = "3.15.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "keras-team";
    repo = "keras";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Q4hs2pejoDambRp+HBqceO10XAqs+CTGO23QC1+kPBA=";
  };

  patches = [
    # tensorflow>=2.22 rejects scalar shapes in tf.reshape
    # https://github.com/keras-team/keras/pull/23342
    (fetchpatch {
      name = "tf-reshape-scalar-shape.patch";
      url = "https://github.com/keras-team/keras/commit/9597b137f33f9876af864e1d868e9f8f9dcac96a.patch";
      includes = [ "keras/src/backend/tensorflow/numpy.py" ];
      hash = "sha256-wF9L7GquJHMAyLs79/fF7mhxE7EhQyistQj9mCI241k=";
    })
  ];

  build-system = [
    setuptools
  ];

  dependencies = [
    absl-py
    h5py
    ml-dtypes
    namex
    numpy
    onnxruntime
    optree
    orbax-checkpoint
    packaging
    rich
    scikit-learn
    tensorflow
    tf2onnx
  ]
  ++ lib.optionals (pythonAtLeast "3.12") [ distutils ];

  pythonImportsCheck = [
    "keras"
    "keras._tf_keras"
  ];

  nativeCheckInputs = [
    dm-tree
    jax
    pandas
    pydot
    pytestCheckHook
    tf-keras
    torch
    writableTmpDirAsHomeHook
  ];

  disabledTests = [
    # Require unpackaged `grain`
    "test_basics_grain"
    "test_fit_with_data_adapter_grain_dataloader"
    "test_fit_with_data_adapter_grain_dataset"
    "test_fit_with_data_adapter_grain_dataset_with_len"
    "test_image_dataset_from_directory_binary_grain"
    "test_image_dataset_from_directory_color_modes_grain"
    "test_image_dataset_from_directory_crop_to_aspect_ratio_grain"
    "test_image_dataset_from_directory_follow_links_grain"
    "test_image_dataset_from_directory_manual_labels_grain"
    "test_image_dataset_from_directory_multiclass_grain"
    "test_image_dataset_from_directory_no_labels_grain"
    "test_image_dataset_from_directory_not_batched_grain"
    "test_image_dataset_from_directory_pad_to_aspect_ratio_grain"
    "test_image_dataset_from_directory_shuffle_grain"
    "test_image_dataset_from_directory_validation_split_grain"
    "test_no_targets_grain"
    "test_not_batched_grain"
    "test_sample_count_grain"
    "test_sampling_rate_grain"
    "test_sequence_stride_grain"
    "test_shuffle_grain"
    "test_start_and_end_index_grain"
    "test_text_dataset_from_directory_binary_grain"
    "test_text_dataset_from_directory_follow_links_grain"
    "test_text_dataset_from_directory_manual_labels_grain"
    "test_text_dataset_from_directory_multiclass_grain"
    "test_text_dataset_from_directory_not_batched_grain"
    "test_text_dataset_from_directory_standalone_grain"
    "test_text_dataset_from_directory_validation_split_grain"
    "test_timeseries_regression_grain"

    # Tries to install the package in the sandbox
    "test_keras_imports"

    # TypeError: this __dict__ descriptor does not support '_DictWrapper' objects
    "test_reloading_default_saved_model"

    # jax >= 0.11.2 serializes StableHLO portable artifacts targeting v1.18.0, which use
    # `vhlo.custom_call_v2`. tensorflow's `XlaCallModule` (StableHLO v1.13.7) cannot
    # deserialize them, breaking `JaxLayer`/`FlaxLayer` native serialization.
    "test_jax_layer_native_serialization"
    "test_jax_layer_stateless"
    "test_jax_layer_training_independent"
    "test_jax_layer_training_state"
    "test_jax_layer_training_state_dtype_policy"
    "test_with_polymorphic_shape_more_than_26_dimension_names"
    "test_with_structures_as_inputs_and_outputs"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Hangs forever
    "test_fit_with_data_adapter"
  ];

  disabledTestPaths = [
    # np.cross is deprecated for 2d arrays starting from numpy 2.5.0
    # ValueError: Both input arrays must be (arrays of) 3-dimensional vectors, but they are 3 and 2 dimensional instead
    "keras/src/ops/numpy_test.py::NumpyTwoInputOpsCorrectnessTest::test_cross"

    # Require unpackaged `grain`
    "keras/src/layers/preprocessing/data_layer_test.py"
    "keras/src/layers/preprocessing/discretization_test.py"
    "keras/src/layers/preprocessing/image_preprocessing/resizing_test.py"
    "keras/src/layers/preprocessing/rescaling_test.py"
    "keras/src/layers/preprocessing/string_lookup_test.py"
    "keras/src/layers/preprocessing/text_vectorization_test.py"
    "keras/src/trainers/data_adapters/grain_dataset_adapter_test.py"

    # These tests succeed when run individually, but crash within the full test suite:
    # ImportError: /nix/store/4bw0x7j3wfbh6i8x3plmzknrdwdzwfla-abseil-cpp-20240722.1/lib/libabsl_cord_internal.so.2407.0.0:
    # undefined symbol: _ZN4absl12lts_2024072216strings_internal13StringifySink6AppendESt17basic_string_viewIcSt11char_traitsIcEE
    "keras/src/export/onnx_test.py"

    # Require internet access
    "integration_tests/dataset_tests"
    "keras/src/applications/applications_test.py"

    # TypeError: test_custom_fit.<locals>.CustomModel.train_step() missing 1 required positional argument: 'data'
    "integration_tests/jax_custom_fit_test.py"

    # RuntimeError: Virtual devices cannot be modified after being initialized
    "integration_tests/tf_distribute_training_test.py"

    # AttributeError: 'CustomModel' object has no attribute 'zero_grad'
    "integration_tests/torch_custom_fit_test.py"

    # Fails for an unclear reason:
    # self.assertLen(list(net.parameters()), 2
    # AssertionError: 0 != 2
    "integration_tests/torch_workflow_test.py"

    # TypeError: this __dict__ descriptor does not support '_DictWrapper' objects
    "keras/src/backend/tensorflow/saved_model_test.py"
  ];

  meta = {
    description = "Multi-backend implementation of the Keras API, with support for TensorFlow, JAX, and PyTorch";
    homepage = "https://keras.io";
    changelog = "https://github.com/keras-team/keras/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
