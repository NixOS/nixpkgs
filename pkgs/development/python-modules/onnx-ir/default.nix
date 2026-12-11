{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  ml-dtypes,
  numpy,
  onnx,
  packaging,
  sympy,
  typing-extensions,

  # tests
  onnxruntime,
  parameterized,
  pytestCheckHook,
  safetensors,
  torch,
  tqdm,
}:

buildPythonPackage (finalAttrs: {
  pname = "onnx-ir";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.0";
=======
<<<<<<< HEAD
  version = "1.1.0";
=======
  version = "1.2.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.2.0";
=======
  version = "1.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "onnx";
    repo = "ir-py";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-nsObjSOql27xzyyXupL7SCa6fjUQuPjGbBzKJRO+nTQ=";
=======
<<<<<<< HEAD
    hash = "sha256-nsObjSOql27xzyyXupL7SCa6fjUQuPjGbBzKJRO+nTQ=";
=======
    hash = "sha256-XSaSqfMCXJXP2EG8CgESH34WTCQxz2rJgTgffTE+hhY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-XSaSqfMCXJXP2EG8CgESH34WTCQxz2rJgTgffTE+hhY=";
=======
    hash = "sha256-nsObjSOql27xzyyXupL7SCa6fjUQuPjGbBzKJRO+nTQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    ml-dtypes
    numpy
    onnx
    packaging
    sympy
    typing-extensions
  ];

  pythonImportsCheck = [ "onnx_ir" ];

  nativeCheckInputs = [
    onnxruntime
    parameterized
    pytestCheckHook
    safetensors
    torch
    tqdm
  ];

  disabledTests = [
    # fixture 'model_info' not found
    "test_model"

    # Flaky:
    # onnx.onnx_cpp2py_export.checker.ValidationError: No Op registered for LabelEncoder with domain_version of 4
    # ==> Context: Bad node spec for node. Name:  OpType: LabelEncoder
    "SerdeTest"

    # Circular dependency with onnxscript
    "test_correct_module_name"

    # AssertionError: BufferError not raised
    # ml-dtypes>=0.7.0 registers its types with NumPy's DLPack support
    "test_tensor_proto_tensor_bfloat16"
    "test_tensor_proto_tensor_float8"
  ];

  disabledTestPaths = [
    # Circular dependency with onnxscript
    "src/onnx_ir/passes/common/common_subexpression_elimination_test.py"

    # ImportError: cannot import name 'hub' from 'onnx'
    # onnx.hub was removed in 1.21.0
    "tools/model_zoo_test/model_zoo_test.py"
  ];

  # Importing onnxruntime in the sandbox crashes on aarch64-linux:
  # Fatal Python error: Aborted
  # See https://github.com/NixOS/nixpkgs/pull/481039
  doCheck = !(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64);

  meta = {
    description = "Efficient in-memory representation for ONNX, in Python";
    homepage = "https://github.com/onnx/ir-py";
    changelog = "https://github.com/onnx/ir-py/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
