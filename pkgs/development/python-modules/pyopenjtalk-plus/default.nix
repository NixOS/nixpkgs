{
  lib,
  stdenv,
  replaceVars,
  buildPythonPackage,
  fetchFromGitHub,
  fetchgit,
  cmake,
  cython,
  numpy,
  setuptools,
  pydantic,
  sudachipy,
  sudachidict-core,
  typing-extensions,
  pytestCheckHook,
  onnxruntime,
  tokenizers,
}:
buildPythonPackage (finalAttrs: {
  pname = "pyopenjtalk-plus";
  version = "0.4.1-post10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tsukumijima";
    repo = "pyopenjtalk-plus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BMMMYFooBav4HnKop3Kmj0/a3xanstuLQ3nvv80L1jQ=";
    fetchSubmodules = true;
  };

  # logic to download these if not present is built in, but won't work in the sandbox, and the files are required for tests
  tsqyomiModelDir = fetchgit {
    url = "https://huggingface.co/tsukumijima/tsqyomi-models";
    rev = "917a89d2c93420d1c43213c1e0232b25f7a6aa5f";
    fetchLFS = true;
    rootDir = "v6";
    hash = "sha256-qmb0FBZvDZGKUeBzndSAGMI3bJlddnRv61RNYO2uwT0=";
  };

  patches = [
    (replaceVars ./tsqyomi_model_dir.patch {
      model_dir = finalAttrs.tsqyomiModelDir;
    })
  ];

  postPatch = ''
    grep -q ${finalAttrs.tsqyomiModelDir.rev} pyopenjtalk/tsqyomi/model.py \
    || (echo "wrong model rev in nix package - see pyopenjtalk/tsqyomi/model.py in source" && exit 1)
  '';

  build-system = [
    cmake
    cython
    numpy
    setuptools
  ];

  dontUseCmakeConfigure = true;

  dependencies = [
    numpy
    pydantic
    sudachipy
    sudachidict-core
    typing-extensions
  ];

  nativeCheckInputs = [
    pytestCheckHook
    onnxruntime
    tokenizers
  ];

  preCheck = ''
    # the built extension modules are only present in $out
    # so we make sure to resolve pyopenjtalk from $out
    mv pyopenjtalk _pyopenjtalk
    # not all files in the dictionary dir are installed into $out
    # however, the tests still need them, so we specify the original dictionary dir
    export OPEN_JTALK_DICT_DIR=_pyopenjtalk/dictionary
  '';

  disabledTestPaths = [
    # these require the marine extra (not packaged in nix, not necessary for piper)
    "tests/test_tsqyomi_regression.py::test_deterministic_reading_postprocessing_preserves_protected_user_dictionary"
    "tests/test_tsqyomi_regression.py::test_deterministic_reading_postprocessing_runs_before_marine"
  ]
  ++
    # onnxruntime.capi.onnxruntime_pybind11_state.NotImplemented
    lib.optional (stdenv.hostPlatform.system == "aarch64-linux") "tests/test_tsqyomi_regression.py";

  pythonImportsCheck = [ "pyopenjtalk" ];

  meta = {
    description = "Python wrapper for OpenJTalk with additional improvements";
    homepage = "https://github.com/tsukumijima/pyopenjtalk-plus";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jcaesar ];
  };
})
